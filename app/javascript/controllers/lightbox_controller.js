import { Controller } from "@hotwired/stimulus"
import GLightbox from "glightbox"

export default class extends Controller {
  connect() {
    console.log("Lightbox Controller Connected");
    this.lightbox = GLightbox({
      selector: '.glightbox',
      touchNavigation: true,
      loop: false,
      zoomable: true,
      closeOnOutsideClick: true
    });
  }

  disconnect() {
    if (this.lightbox) {
      this.lightbox.destroy()
    }
  }
}
