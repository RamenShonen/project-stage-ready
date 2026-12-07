class ProductionsController < ApplicationController
  before_action :set_organization
  before_action :require_production_manager, only: %i[new create]
  around_action :use_hong_kong_time

  def index
    @productions = visible_productions.order(:show_date, :name, :id)
  end

  def show
    @production = visible_productions.find(params[:id])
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

  def set_organization
    @membership = current_user.memberships.find_by!(organization_id: params.expect(:organization_id))
    @organization = @membership.organization
  end

  def require_production_manager
    return if @membership.production_manager?

    redirect_to organization_productions_path(@organization), status: :see_other,
      alert: "Only production managers can create productions."
  end

  def visible_productions
    productions = @organization.productions
    return productions if @membership.production_manager?

    productions.where(id: @membership.production_assignments.select(:production_id))
  end

  def use_hong_kong_time(&action)
    Time.use_zone("Hong Kong", &action)
  end

  def production_params
    params.expect(production: %i[name venue show_date crew_call_at])
  end
end
