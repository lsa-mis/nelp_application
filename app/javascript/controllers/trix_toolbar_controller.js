import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.enableButtons()
  }

  enableButtons() {
    this.element.querySelectorAll("trix-toolbar button[tabindex='-1']").forEach(button => {
      button.removeAttribute("tabindex")
    })
  }

  activate(event) {
    const button = event.target.closest("trix-toolbar button:enabled")
    // Native keyboard and assistive-technology clicks have no pointer click count.
    // Trix performs toolbar commands on mousedown to preserve the editor selection.
    if (button && event.detail === 0) {
      button.dispatchEvent(new MouseEvent("mousedown", { bubbles: true, cancelable: true }))
    }
  }
}
