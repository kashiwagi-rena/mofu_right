module UploadHelper
  def cat_image
    Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/cat.png"), "image/png")
  end
end

RSpec.configure do |config|
  config.include UploadHelper
end
