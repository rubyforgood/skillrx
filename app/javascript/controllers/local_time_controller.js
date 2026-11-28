import { Controller } from "@hotwired/stimulus"

// Shows a <time datetime="..."> in the viewer's own time zone. The server can't know it, so it
// renders UTC (marked "UTC" when the time of day shows) and this rewrites the text in the browser,
// as GitHub and Linear do. Same wording as the server: "Nov 25, 2026" or "Nov 25, 2026 at 2:21 PM".
// The full date, time and zone are in the tooltip. Used by shared/_record_meta.
export default class extends Controller {
  static values = { withTime: Boolean }

  connect() {
    const date = new Date(this.element.getAttribute("datetime"))
    if (Number.isNaN(date.getTime())) return

    const day = date.toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" })
    if (this.withTimeValue) {
      const time = date.toLocaleTimeString("en-US", { hour: "numeric", minute: "2-digit" })
      this.element.textContent = `${day} at ${time}`
    } else {
      this.element.textContent = day
    }
    this.element.title = date.toLocaleString("en-US", { dateStyle: "long", timeStyle: "short" }) +
      " " + date.toLocaleTimeString("en-US", { timeZoneName: "short" }).split(" ").pop()
  }
}
