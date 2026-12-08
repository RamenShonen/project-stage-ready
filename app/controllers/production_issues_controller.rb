class ProductionIssuesController < ApplicationController
  include ProductionAccess

  before_action :set_production
  before_action :require_manager, only: :resolve
  around_action :use_hong_kong_time

  def index
    load_issues
  end

  def create
    attributes = params.expect(production_issue: %i[title department severity description])
    @issue = @production.production_issues.build(attributes.merge(reported_by: current_user))
    if @issue.save
      redirect_to_issues("Issue reported.")
    else
      load_issues
      render :index, status: 422
    end
  end

  def resolve
    @resolving_issue = @production.production_issues.find(params.expect(:id))
    note = params.expect(production_issue: [ :resolution_note ])[:resolution_note]
    if @resolving_issue.resolve(by: current_user, note: note)
      redirect_to_issues("Issue resolved.")
    else
      load_issues
      render :index, status: 422
    end
  end

  private

  def load_issues
    @issues = @production.production_issues.includes(:reported_by, :resolved_by).order(id: :desc)
    @issue ||= @production.production_issues.build
  end

  def redirect_to_issues(notice)
    redirect_to organization_production_issues_path(@organization, @production), status: :see_other, notice: notice
  end
end
