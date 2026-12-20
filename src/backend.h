#pragma once

#include <QDate>
#include <QObject>
#include <QTimer>

// The payday schedule: how many days are left, when the next payday falls,
// and the monthly day the user picked, saved atomically as JSON.
class Backend : public QObject {
    Q_OBJECT
    Q_PROPERTY(int payday READ payday NOTIFY stateChanged)
    Q_PROPERTY(int daysLeft READ daysLeft NOTIFY stateChanged)
    Q_PROPERTY(bool isPayday READ isPayday NOTIFY stateChanged)
    Q_PROPERTY(QDate upcomingPayday READ upcomingPayday NOTIFY stateChanged)
    Q_PROPERTY(bool upcomingClamped READ upcomingClamped NOTIFY stateChanged)
    Q_PROPERTY(QString saveError READ saveError NOTIFY saveErrorChanged)
    Q_PROPERTY(int encouragementIndex READ encouragementIndex NOTIFY encouragementChanged)
    Q_PROPERTY(int encouragementCount READ encouragementCount CONSTANT)

public:
    // An empty path uses ~/.config/payday/config.json. A valid `today` freezes
    // the clock for tests; otherwise the view rolls over at midnight by itself.
    explicit Backend(const QString &configPath = {}, const QDate &today = {}, QObject *parent = nullptr);

    int payday() const { return m_payday; }
    int daysLeft() const { return m_daysLeft; }
    bool isPayday() const { return m_isPayday; }
    QDate upcomingPayday() const { return m_upcomingPayday; }
    bool upcomingClamped() const { return m_upcomingClamped; }
    QString saveError() const { return m_saveError; }
    int encouragementIndex() const { return m_encouragementIndex; }
    int encouragementCount() const { return kEncouragementCount; }

    Q_INVOKABLE bool setPayday(int day);
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void nextEncouragement();

signals:
    void stateChanged();
    void saveErrorChanged();
    void encouragementChanged();

private:
    QDate today() const;
    void load();
    void recompute();
    void scheduleMidnight();
    bool fail(const QString &error);

    // Keep in sync with the phrases bound in Main.qml.
    static constexpr int kEncouragementCount = 12;

    QString m_configPath;
    QDate m_fixedToday;
    QTimer m_midnight;
    int m_payday = 1;
    int m_daysLeft = 0;
    bool m_isPayday = false;
    QDate m_upcomingPayday;
    bool m_upcomingClamped = false;
    QString m_saveError;
    int m_encouragementIndex = 0;
};
