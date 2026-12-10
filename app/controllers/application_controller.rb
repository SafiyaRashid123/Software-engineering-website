class ApplicationController < ActionController::Base
  before_action :require_login
  helper_method :current_user

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def require_login
    redirect_to login_path, alert: 'Please sign in first.' unless current_user
  end

  def membership_for(classroom)
    current_user.memberships.find_by!(classroom: classroom)
  end

  def require_instructor!(classroom)
    head :forbidden unless membership_for(classroom).role == 'instructor'
  end
end
