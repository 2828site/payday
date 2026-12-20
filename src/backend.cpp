#include "backend.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRandomGenerator>
#include <QSaveFile>
#include <QStandardPaths>
#include <limits>

namespace {

// A payday past the end of a short month falls on that month's last day.
QDate paydayInMonth(int year, int month, int payday, bool *clamped = nullptr) {
    const int lastDay = QDate(year, month, 1).daysInMonth();
    if (clamped)
        *clamped = payday > lastDay;
    return QDate(year, month, qMin(payday, lastDay));
}

} // namespace

Backend::Backend(const QString &configPath, const QDate &today, QObject *parent)
    : QObject(parent), m_configPath(configPath), m_fixedToday(today) {
    if (m_configPath.isEmpty()) {
        m_configPath = QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation) + "/config.json";
    }
    m_midnight.setSingleShot(true);
    connect(&m_midnight, &QTimer::timeout, this, &Backend::refresh);
    load();
    recompute();
    scheduleMidnight();
    m_encouragementIndex = static_cast<int>(QRandomGenerator::global()->bounded(kEncouragementCount));
}

QDate Backend::today() const {
    return m_fixedToday.isValid() ? m_fixedToday : QDate::currentDate();
}

void Backend::load() {
    m_payday = 1;
    QFile file(m_configPath);
    if (!file.open(QIODevice::ReadOnly))
        return;
    const QJsonDocument document = QJsonDocument::fromJson(file.readAll());
    if (!document.isObject())
        return;
    const QJsonValue value = document.object().value("payday");
    if (!value.isDouble())
        return;
    const double raw = value.toDouble();
    if (raw < 1 || raw > 31)
        return;
    const int day = static_cast<int>(raw);
    if (raw == day)
        m_payday = day;
}

void Backend::recompute() {
    const QDate now = today();
    bool thisMonthClamped = false;
    const QDate thisMonthTarget = paydayInMonth(now.year(), now.month(), m_payday, &thisMonthClamped);

    const QDate nextMonthStart = QDate(now.year(), now.month(), 1).addMonths(1);
    bool nextMonthClamped = false;
    const QDate nextMonth = paydayInMonth(nextMonthStart.year(), nextMonthStart.month(), m_payday, &nextMonthClamped);

    if (now <= thisMonthTarget) {
        m_daysLeft = static_cast<int>(now.daysTo(thisMonthTarget));
        m_isPayday = now == thisMonthTarget;
        if (m_isPayday) {
            m_upcomingPayday = nextMonth;
            m_upcomingClamped = nextMonthClamped;
        } else {
            m_upcomingPayday = thisMonthTarget;
            m_upcomingClamped = thisMonthClamped;
        }
    } else {
        m_daysLeft = static_cast<int>(now.daysTo(nextMonth));
        m_isPayday = false;
        m_upcomingPayday = nextMonth;
        m_upcomingClamped = nextMonthClamped;
    }
}

bool Backend::fail(const QString &error) {
    if (m_saveError != error) {
        m_saveError = error;
        emit saveErrorChanged();
    }
    return false;
}

bool Backend::setPayday(int day) {
    if (day < 1 || day > 31)
        return fail(tr("Payday must be between 1 and 31."));

    QDir directory = QFileInfo(m_configPath).absoluteDir();
    if (!directory.exists() && !directory.mkpath("."))
        return fail(tr("Could not create %1.").arg(directory.absolutePath()));

    QSaveFile file(m_configPath);
    file.setDirectWriteFallback(false);
    if (!file.open(QIODevice::WriteOnly))
        return fail(file.errorString());
    const QByteArray json = QJsonDocument(QJsonObject{{"payday", day}}).toJson(QJsonDocument::Indented);
    if (file.write(json) != json.size()) {
        const QString error = file.errorString();
        file.cancelWriting();
        return fail(error);
    }
    if (!file.commit())
        return fail(file.errorString());

    m_payday = day;
    recompute();
    if (!m_saveError.isEmpty()) {
        m_saveError.clear();
        emit saveErrorChanged();
    }
    emit stateChanged();
    scheduleMidnight();
    return true;
}

void Backend::refresh() {
    const int oldDaysLeft = m_daysLeft;
    const bool oldIsPayday = m_isPayday;
    const QDate oldUpcoming = m_upcomingPayday;
    const bool oldClamped = m_upcomingClamped;
    recompute();
    if (m_daysLeft != oldDaysLeft || m_isPayday != oldIsPayday || m_upcomingPayday != oldUpcoming
        || m_upcomingClamped != oldClamped) {
        emit stateChanged();
    }
    scheduleMidnight();
}

void Backend::nextEncouragement() {
    if (kEncouragementCount <= 1)
        return;
    // Pick any other line so a click or R always changes the text.
    const int step = 1 + QRandomGenerator::global()->bounded(kEncouragementCount - 1);
    m_encouragementIndex = (m_encouragementIndex + step) % kEncouragementCount;
    emit encouragementChanged();
}

void Backend::scheduleMidnight() {
    m_midnight.stop();
    if (m_fixedToday.isValid())
        return;
    const QDateTime now = QDateTime::currentDateTime();
    const QDateTime nextMidnight = now.date().addDays(1).startOfDay();
    // A second past midnight keeps the date rollover clear of clock rounding.
    const qint64 delay = qBound<qint64>(qint64(1000), now.msecsTo(nextMidnight) + 1000,
                                        qint64(std::numeric_limits<int>::max()));
    m_midnight.start(static_cast<int>(delay));
}
