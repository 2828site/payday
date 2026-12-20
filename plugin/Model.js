// Pure config and date math for the Payday bar widget, kept Qt-free so it can
// be checked under node (tests/payday_plugin_test.js).

// Mirrors Backend::load(): a missing or malformed file falls back to day 1.
function parsePayday(raw) {
  try {
    var parsed = JSON.parse(String(raw || ""))
    if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) return 1
    var day = parsed.payday
    if (typeof day !== "number" || !isFinite(day) || Math.floor(day) !== day || day < 1 || day > 31) return 1
    return day
  } catch (error) {
    return 1
  }
}

// A day past the end of a short month falls on that month's last day.
function paydayInMonth(year, month, day) {
  var lastDay = new Date(year, month + 1, 0).getDate()
  return new Date(year, month, Math.min(day, lastDay))
}

// daysLeft counts today as zero on payday, and upcoming is always the next
// payday strictly after today (next month on payday itself).
function schedule(day, today) {
  var payday = Math.floor(Number(day))
  if (!isFinite(payday) || payday < 1 || payday > 31) payday = 1

  var date = today instanceof Date ? today : new Date()
  var year = date.getFullYear()
  var month = date.getMonth()
  var current = new Date(year, month, date.getDate())
  var thisMonth = paydayInMonth(year, month, payday)
  var nextMonth = paydayInMonth(year, month + 1, payday)

  var target
  var upcoming
  var isPayday = false
  if (current.getTime() < thisMonth.getTime()) {
    target = thisMonth
    upcoming = thisMonth
  } else if (current.getTime() === thisMonth.getTime()) {
    target = current
    upcoming = nextMonth
    isPayday = true
  } else {
    target = nextMonth
    upcoming = nextMonth
  }

  function utc(date) {
    return Date.UTC(date.getFullYear(), date.getMonth(), date.getDate())
  }

  return {
    daysLeft: Math.round((utc(target) - utc(current)) / 86400000),
    isPayday: isPayday,
    upcoming: upcoming
  }
}

if (typeof module !== "undefined") {
  module.exports = {
    parsePayday: parsePayday,
    paydayInMonth: paydayInMonth,
    schedule: schedule
  }
}
