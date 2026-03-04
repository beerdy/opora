import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["selector"]

  connect() {
    this.city = localStorage.getItem("selectedCity") || "Липецк"
    document.cookie = `selectedCity=${encodeURIComponent(this.city)}; path=/; max-age=31536000`

    this.selectorTargets.forEach(target => {
      target.value = this.city
    })

    this.applyCityReplacements()
  }

  change(event) {
    const newCity = event.target.value
    localStorage.setItem("selectedCity", newCity)
    document.cookie = `selectedCity=${encodeURIComponent(newCity)}; path=/; max-age=31536000`
    window.location.reload()
  }

  applyCityReplacements() {
    const city = this.city

    // 1. Replace in title
    if (document.title.includes("[[город]]")) {
      document.title = document.title.replace(/\[\[город\]\]/g, city)
    }

    // 2. Replace in meta descriptions and OG tags
    const metas = document.querySelectorAll('meta[name="description"], meta[property="og:title"], meta[property="og:description"]')
    metas.forEach(meta => {
      if (meta.content.includes("[[город]]")) {
        meta.content = meta.content.replace(/\[\[город\]\]/g, city)
      }
    })

    // 3. Walk all text nodes in the DOM
    const walker = document.createTreeWalker(
      document.body,
      NodeFilter.SHOW_TEXT,
      null,
      false
    )

    let node
    const nodesToReplace = []

    // We must collect nodes first, since replacing the nodeValue might interfere with the walker in some older browsers
    while ((node = walker.nextNode())) {
      if (node.nodeValue.includes("[[город]]")) {
        nodesToReplace.push(node)
      }
    }

    nodesToReplace.forEach(n => {
      n.nodeValue = n.nodeValue.replace(/\[\[город\]\]/g, city)
    })
  }
}
