class User
  include Mongoid::Document

  field :name, type: String
end

# TODO remove
Mongoid.raise_not_found_error = false
