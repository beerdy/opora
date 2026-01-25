import { Controller } from "@hotwired/stimulus"
import GLightbox from "glightbox"

export default class extends Controller {
  static targets = ["main", "thumbnail"]

  connect() {
    this.initLightbox()
  }

  disconnect() {
    if (this.lightbox) {
      this.lightbox.destroy()
    }
  }

  initLightbox() {
    this.lightbox = GLightbox({
      selector: '.glightbox',
      touchNavigation: true,
      loop: true,
      autoplayVideos: true
    });
  }

  select(event) {
    const selectedUrl = event.currentTarget.dataset.largeUrl
    const index = parseInt(event.currentTarget.dataset.index)

    // Update active state in our Stimulus controller (visual only)
    this.updateMainImage(selectedUrl)
    this.updateThumbnailState(index)

    // Update our internal index tracker
    this.currentIndex = index
  }

  openLightbox(event) {
    event.preventDefault()
    // Open GLightbox at the current index
    const index = this.currentIndex || 0
    this.lightbox.openAt(index)
  }

  updateMainImage(url) {
    this.mainTarget.style.opacity = "0.5"
    setTimeout(() => {
      this.mainTarget.src = url
      this.mainTarget.style.opacity = "1"
    }, 150)
  }

  updateThumbnailState(activeIndex) {
    this.thumbnailTargets.forEach((thumb, index) => {
      if (index === activeIndex) {
        thumb.classList.remove("opacity-70", "hover:opacity-100")
        thumb.classList.add("ring-2", "ring-teal-500", "ring-offset-2")
      } else {
        thumb.classList.add("opacity-70", "hover:opacity-100")
        thumb.classList.remove("ring-2", "ring-teal-500", "ring-offset-2")
      }
    })
  }
}
