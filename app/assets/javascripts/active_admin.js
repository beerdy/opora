//= require active_admin/base

(function() {
  var modalElement, modalImage, closeButton, escapeHandlerBound = false;

  function disableTurboInAdmin() {
    if (!window.Turbo) return;
    if (!window.location.pathname.startsWith("/admin")) return;

    if (document.documentElement) {
      document.documentElement.setAttribute("data-turbo", "false");
    }

    if (document.body) {
      document.body.setAttribute("data-turbo", "false");
    }
  }

  function ensureModalElements() {
    if (modalElement) return modalElement;
    if (!document.body) return null;

    modalElement = document.createElement("div");
    modalElement.id = "aa-image-modal";
    modalElement.className = "aa-image-modal";
    modalElement.setAttribute("aria-hidden", "true");
    modalElement.innerHTML = [
      '<div class="aa-image-modal__backdrop" data-role="modal-backdrop"></div>',
      '<div class="aa-image-modal__dialog" role="dialog" aria-modal="true">',
        '<button type="button" class="aa-image-modal__close" aria-label="Close image preview">&times;</button>',
        '<img class="aa-image-modal__image" alt="Product image preview" />',
      '</div>'
    ].join("");

    document.body.appendChild(modalElement);
    modalImage = modalElement.querySelector(".aa-image-modal__image");
    closeButton = modalElement.querySelector(".aa-image-modal__close");

    modalElement.addEventListener("click", function(event) {
      if (event.target === modalElement || event.target.dataset.role === "modal-backdrop") {
        closeModal();
      }
    });

    if (closeButton) {
      closeButton.addEventListener("click", closeModal);
    }

    if (!escapeHandlerBound) {
      document.addEventListener("keydown", handleEscapeKey);
      escapeHandlerBound = true;
    }

    return modalElement;
  }

  function openModal(url, altText) {
    var modal = ensureModalElements();
    if (!modal || !modalImage) return;

    modalImage.src = url;
    modalImage.alt = altText || "Product image preview";

    modal.classList.add("is-active");
    modal.setAttribute("aria-hidden", "false");
  }

  function closeModal() {
    if (!modalElement || !modalImage) return;

    modalElement.classList.remove("is-active");
    modalElement.setAttribute("aria-hidden", "true");
    modalImage.removeAttribute("src");
  }

  function handleEscapeKey(event) {
    if (event.key === "Escape" && modalElement && modalElement.classList.contains("is-active")) {
      closeModal();
    }
  }

  function handlePreviewClick(event) {
    var button = event.target.closest("[data-image-modal-target]");
    if (!button) return;

    event.preventDefault();

    var imageUrl = button.dataset.imageModalTarget;
    if (!imageUrl) return;

    var altText = button.dataset.imageModalAlt || button.getAttribute("aria-label") || "Product image preview";
    openModal(imageUrl, altText);
  }

  function initImagePreviewModal() {
    document.removeEventListener("click", handlePreviewClick, true);
    document.addEventListener("click", handlePreviewClick, true);
  }

  function initializeAdminUI() {
    disableTurboInAdmin();
    initImagePreviewModal();
  }

  document.addEventListener("DOMContentLoaded", initializeAdminUI);
  document.addEventListener("turbo:load", initializeAdminUI);
})();
