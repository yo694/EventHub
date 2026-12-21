class HomeController < ApplicationController
  def index
    @events = Event.where(status: :published)
                               .where("start_time > ?", Time.current)

    if params[:search].present?
      search_term = "%#{params[:search].strip}%"

      @events = @events.where(
        "title LIKE :search OR city LIKE :search OR venue LIKE :search",
        search: search_term
      )
    end

    @events = @events.order(start_time: :asc)
    
    @pagy, @events = pagy(:offset, @events, limit: 10)
  end
end
