// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import ProductGalleryController from "controllers/product_gallery_controller"
import MobileMenuController from "controllers/mobile_menu_controller"
import LightboxController from "controllers/lightbox_controller"

application.register("product-gallery", ProductGalleryController)
application.register("mobile-menu", MobileMenuController)
application.register("lightbox", LightboxController)
