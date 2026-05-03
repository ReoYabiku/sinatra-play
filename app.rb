require 'sinatra'

TODOS = []

get '/' do
  @todos = TODOS
  erb :index
end
