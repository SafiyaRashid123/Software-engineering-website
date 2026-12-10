class AssignmentsController < ApplicationController
  before_action :load_assignment

  def show; end

  def update
    round = @assignment.submission.round
    return redirect_to assignment_path(@assignment), alert: 'The deadline has passed.' if round.closed?
    return redirect_to assignment_path(@assignment), alert: 'Feedback cannot be empty.' if params[:feedback].to_s.strip.empty?
    @assignment.update!(feedback: params[:feedback])
    redirect_to assignment_path(@assignment), notice: 'Feedback saved.'
  end

  private

  def load_assignment
    # Scope the lookup before displaying work so direct URLs cannot bypass assignment checks.
    @assignment = Assignment.includes(submission: :round).find_by!(id: params[:id], reviewer: current_user)
    head :forbidden unless current_user.memberships.exists?(classroom: @assignment.submission.round.classroom, role: 'student')
  end
end
