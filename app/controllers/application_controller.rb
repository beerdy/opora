class ApplicationController < ActionController::Base
  before_action :set_global_setting
  helper_method :current_city

  private

  def current_city
    cookies[:selectedCity].presence || "Липецк"
  end

  def set_global_setting
    @setting = Setting.instance
  end
end
