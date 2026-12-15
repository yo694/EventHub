class HomeController < ApplicationController
  def index
    @events = Event.where(status: :published)
    .where("start_time > ?", Time.current)
    .order(start_time: :asc)
  end
end
