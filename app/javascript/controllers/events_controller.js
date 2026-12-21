import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["list", "template", "row"]

  add() {
    const html = this.templateTarget.innerHTML.replaceAll("NEW_INDEX", String(this.rowTargets.length))
    this.listTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    if (this.rowTargets.length === 1) return
    event.target.closest("[data-events-target='row']").remove()
  }
}
