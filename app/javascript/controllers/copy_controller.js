import { Controller } from "@hotwired/stimulus"

// Copies the source target's text. The button says "Copied" for two seconds, and the status target
// (a polite live region) announces it to screen readers. Used by shared/_record_meta (UID).
export default class extends Controller {
  static targets = ["source", "button", "status"]

  async copy() {
    let message = "Copied"
    try {
      await navigator.clipboard.writeText(this.sourceTarget.textContent.trim())
    } catch {
      message = "Couldn't copy"
    }
    this.buttonTarget.textContent = message
    if (this.hasStatusTarget) this.statusTarget.textContent = message
    clearTimeout(this.timer)
    this.timer = setTimeout(() => {
      this.buttonTarget.textContent = "Copy"
      if (this.hasStatusTarget) this.statusTarget.textContent = ""
    }, 2000)
  }
}
