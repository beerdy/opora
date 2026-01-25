class ApplicationController < ActionController::Base
  before_action :set_global_setting

  private

  def set_global_setting
    @setting = Setting.instance
  end
end
