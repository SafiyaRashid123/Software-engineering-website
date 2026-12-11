class RoundsController < ApplicationController
  before_action :load_classroom
  before_action :load_round, only: [:show, :assign, :release, :reopen, :submit]
  before_action :instructor_only, only: [:new, :create, :assign, :release, :reopen]

  def new
    @round = @classroom.rounds.new
  end

  def create
    @round = @classroom.rounds.new(round_params)
    if @round.save
      redirect_to classroom_round_path(@classroom, @round), notice: 'Round created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @membership = membership_for(@classroom)
    if @membership.role == 'instructor'
      @submissions = @round.submissions.includes(:user, assignments: :reviewer)
    else
      @submission = @round.submissions.find_by(user: current_user)
      @assignments = Assignment.joins(:submission).where(reviewer: current_user, submissions: { round_id: @round.id }).includes(submission: :user)
    end
  end

  def submit
    return head :forbidden unless membership_for(@classroom).role == 'student'
    message = nil
    # Serialize submissions and assignment changes for the same round.
    @round.with_lock do
      if @round.closed?
        message = 'The deadline has passed.'
      elsif @round.results_open?
        message = 'Submissions are closed because results have been released.'
      else
        submission = @round.submissions.find_or_initialize_by(user: current_user)
        new_submission = submission.new_record?
        submission.content = params[:content]
        if submission.save
          if new_submission && Assignment.joins(:submission).where(submissions: { round_id: @round.id }).exists?
            # Keep existing reviews intact and assign the least-loaded eligible peer.
            reviewer = @classroom.users.joins(:memberships)
              .where(memberships: { classroom_id: @classroom.id, role: 'student' })
              .where(id: @round.submissions.where.not(user_id: current_user.id).select(:user_id))
              .min_by { |user| [Assignment.joins(:submission).where(reviewer: user, submissions: { round_id: @round.id }).count, user.id] }
            unless reviewer
              message = 'No eligible reviewer is available. Please contact the instructor.'
              raise ActiveRecord::Rollback
            end
            Assignment.create!(submission: submission, reviewer: reviewer)
          end
        else
          message = submission.errors.full_messages.to_sentence
        end
      end
    end
    redirect_to classroom_round_path(@classroom, @round), **(message ? { alert: message } : { notice: 'Work saved.' })
  end

  def assign
    submissions = @round.submissions.order(:id).to_a
    return redirect_to classroom_round_path(@classroom, @round), alert: 'At least two submissions are needed.' if submissions.size < 2
    return redirect_to classroom_round_path(@classroom, @round), alert: 'Assignments are closed.' if @round.closed? || @round.results_open?
    return redirect_to classroom_round_path(@classroom, @round), alert: 'Reviewers have already been assigned.' if Assignment.joins(:submission).where(submissions: { round_id: @round.id }).exists?
    # A circular assignment gives each submission one reviewer without self-review.
    @round.with_lock do
      if @round.closed? || @round.results_open? || Assignment.joins(:submission).where(submissions: { round_id: @round.id }).exists?
        return redirect_to classroom_round_path(@classroom, @round), alert: 'Assignments are closed or already assigned.'
      end
      submissions = @round.submissions.order(:id).to_a
      submissions.each_with_index do |submission, index|
        Assignment.create!(submission: submission, reviewer: submissions[(index + 1) % submissions.size].user)
      end
    end
    redirect_to classroom_round_path(@classroom, @round), notice: 'Reviewers assigned.'
  rescue ActiveRecord::RecordInvalid => e
    redirect_to classroom_round_path(@classroom, @round), alert: e.record.errors.full_messages.to_sentence
  end

  def release
    released = false
    @round.with_lock do
      if Assignment.joins(:submission).where(submissions: { round_id: @round.id }).exists?
        @round.update!(results_open: true)
        released = true
      end
    end
    if released
      redirect_to classroom_round_path(@classroom, @round), notice: 'Feedback is now visible to its authors.'
    else
      redirect_to classroom_round_path(@classroom, @round), alert: 'Assign reviewers before releasing feedback.'
    end
  end

  def reopen
    reopened = false
    @round.with_lock do
      # Reopening is limited to rounds with no assignments, preserving released feedback.
      if @round.results_open? && !Assignment.joins(:submission).where(submissions: { round_id: @round.id }).exists?
        @round.update!(results_open: false)
        reopened = true
      end
    end
    if reopened
      redirect_to classroom_round_path(@classroom, @round), notice: 'Round reopened for reviewer assignment.'
    else
      redirect_to classroom_round_path(@classroom, @round), alert: 'Only released rounds without assignments can be reopened.'
    end
  end

  private

  def load_classroom
    @classroom = current_user.classrooms.find(params[:classroom_id])
  end

  def load_round
    @round = @classroom.rounds.find(params[:id])
  end

  def instructor_only
    require_instructor!(@classroom)
  end

  def round_params
    params.require(:round).permit(:title, :instructions, :deadline)
  end
end
