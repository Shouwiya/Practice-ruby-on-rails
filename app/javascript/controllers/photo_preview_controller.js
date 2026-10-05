import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["image"]

  preview(event) {
    if (this.objectUrl) URL.revokeObjectURL(this.objectUrl)
    const file = event.target.files[0]
    this.imageTarget.hidden = !file || !["image/jpeg", "image/png", "image/webp"].includes(file.type)
    if (!this.imageTarget.hidden) {
      this.objectUrl = URL.createObjectURL(file)
      this.imageTarget.src = this.objectUrl
    }
  }

  disconnect() {
    if (this.objectUrl) URL.revokeObjectURL(this.objectUrl)
  }
}
