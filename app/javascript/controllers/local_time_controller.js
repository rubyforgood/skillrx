import { Controller } from "@hotwired/stimulus"

// Shows a <time datetime="..."> in the viewer's own time zone. The server can't know it, so it
// renders UTC (marked "UTC" when the time of day shows) and this rewrites the text in the browser,
// as GitHub and Linear do. Same wording as the server: "Nov 25, 2026" or "Nov 25, 2026 at 2:21 PM".
// With show-zone, the zone follows the time: "ET", "PT", or "GMT+3" where a zone has no short name
// (Kenya). The full date, time and zone are in the tooltip. Used by shared/_record_meta and
// import reports (ImportReportsHelper#import_time).
export default class extends Controller {
  static values = { withTime: Boolean, showZone: Boolean }

  connect() {
    const date = new Date(this.element.getAttribute("datetime"))
    if (Number.isNaN(date.getTime())) return

    const day = date.toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" })
    if (this.withTimeValue) {
      const time = date.toLocaleTimeString("en-US", { hour: "numeric", minute: "2-digit" })
      const zone = this.showZoneValue ? ` ${shortZone(date)}` : ""
      this.element.textContent = `${day} at ${time}${zone}`
    } else {
      this.element.textContent = day
    }
    this.element.title = date.toLocaleString("en-US", { dateStyle: "long", timeStyle: "short" }) +
      " " + zoneName(date, "short")
  }
}

function zoneName(date, style) {
  try {
    return new Intl.DateTimeFormat("en-US", { timeZoneName: style }).formatToParts(date)
      .find((part) => part.type === "timeZoneName")?.value ?? ""
  } catch {
    return "" // an engine without this style
  }
}

// "ET", "PT", "CT", "MT": the generic US abbreviations, which don't change with daylight saving.
// Elsewhere the generic name is long ("Kenya Time"), so use the offset ("GMT+3"); UTC stays "UTC".
function shortZone(date) {
  const generic = zoneName(date, "shortGeneric")
  if (/^[A-Z]{2,4}$/.test(generic)) return generic
  const specific = zoneName(date, "short")
  return specific === "GMT" || specific === "GMT+0" ? "UTC" : specific
}
