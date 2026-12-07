class ProductionsController < ApplicationController
  before_action :set_organization
  around_action :use_hong_kong_time

  def index
    @productions = @organization.productions.order(:show_date, :name, :id)
  end

  def show
    @production = @organization.productions.find(params[:id])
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
    @organization = Organization.find(params[:organization_id])
  end

  def use_hong_kong_time(&action)
    Time.use_zone("Hong Kong", &action)
  end

  def production_params
    params.expect(production: %i[name venue show_date crew_call_at])
  end
end
