require 'debug'
require 'erb'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader
    helpers ERB::Util

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/' do
      redirect '/todos'
    end

    get '/todos' do
      @todos = db.execute('SELECT * FROM todos')
      ap @todos
      erb(:'todos/index')
    end
    get '/todos/new' do
      erb(:'todos/new')
    end

    post '/todos' do
      name = params["name"]
      description = params["description"]

      db.execute(
        'insert INTO todos (name, description) VALUES (?, ?)',
        [name, description]
      )

      redirect '/todos'
    end
    post '/todos/:id/delete' do |id|
      db.execute('DELETE FROM todos WHERE id = ?', [id])
      redirect '/todos'
    end
    
      get '/todos/:id' do
      @todo = db.get_first_row('SELECT * FROM todos WHERE id = ?', [params[:id]])
      halt 404, 'Uppgiften finns inte.' unless @todo
      erb(:'todos/show')
    end

    

end
