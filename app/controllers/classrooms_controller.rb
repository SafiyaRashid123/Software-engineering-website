class ClassroomsController < ApplicationController
  def index
    @classrooms = current_user.classrooms.order(:name)
  end

  def show
    @classroom = current_user.classrooms.find(params[:id])
    @membership = membership_for(@classroom)
    @rounds = @classroom.rounds.order(deadline: :desc)
    @rounds = @rounds.where('title LIKE ?', "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%") if params[:q].present?
  end
end
