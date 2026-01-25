import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "toggleButton"]

  connect() {
    this.isOpen = false
    this.update()
  }

  toggle(event) {
    if (event) event.preventDefault()
    this.isOpen = !this.isOpen
    this.update()
  }

  close(event) {
    this.isOpen = false
    this.update()
  }

  update() {
    if (this.hasPanelTarget) {
      this.panelTarget.classList.toggle("hidden", !this.isOpen)
      this.panelTarget.setAttribute("aria-hidden", String(!this.isOpen))
    }

    if (this.hasToggleButtonTarget) {
      this.toggleButtonTarget.setAttribute("aria-expanded", String(this.isOpen))
      this.toggleButtonTarget.classList.toggle("text-teal-600", this.isOpen)
    }
  }
}
