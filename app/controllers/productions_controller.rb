class ProductionsController < ApplicationController
  include ProductionAccess

  before_action :require_production_manager, only: %i[new create]
  before_action :require_manager, only: :approve_ready
  before_action :set_visible_production, only: %i[show approve_ready]
  around_action :use_hong_kong_time

  def index
    @productions = visible_productions.order(:show_date, :name, :id)
  end

  def show
    load_readiness
  end

  def approve_ready
    approved = @production.with_lock do
      load_readiness
      if @readiness.blockers.empty?
        unless @ready
          @production.production_approvals.create!(approved_by: current_user, readiness_digest: @readiness.digest)
        end
        true
      else
        false
      end
    end

    if approved
      redirect_to [ @organization, @production ], status: :see_other, notice: "Production marked Ready."
    else
      flash.now[:alert] = "Ready approval blocked. Review the items below."
      render :show, status: 422
    end
  end

  def new
    @production = @organization.productions.build
  end

  def create
    @production = @organization.productions.build(production_params)

    if @production.save
      redirect_to [ @organization, @production ], status: :see_other, notice: "Production created."
    else
      render :new, status: 422
    end
  end

  private

  def set_visible_production
    @production = visible_productions.find(params.expect(:id))
  end

  def load_readiness
    @readiness = ProductionReadiness.new(@production)
    @approvals = @production.production_approvals.includes(:approved_by).order(id: :desc).limit(5).to_a
    @ready = @readiness.approved?(@approvals.first)
  end

  def require_production_manager
    return if @membership.production_manager?

    redirect_to organization_productions_path(@organization), status: :see_other,
      alert: "Only production managers can create productions."
  end

  def production_params
    params.expect(production: %i[name venue show_date crew_call_at])
  end
end
