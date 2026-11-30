import { Controller } from "@hotwired/stimulus"

// Filters a checkbox list by name as you type (users form, Providers; shown past eight providers).
// Hides rows that don't match; checked boxes stay checked and are still submitted.
export default class extends Controller {
  static targets = ["input", "item", "empty"]

  filter() {
    const query = this.inputTarget.value.trim().toLowerCase()
    let shown = 0
    this.itemTargets.forEach((item) => {
      const match = !query || item.dataset.name.includes(query)
      item.hidden = !match
      if (match) shown++
    })
    if (this.hasEmptyTarget) this.emptyTarget.hidden = shown > 0
  }
}
