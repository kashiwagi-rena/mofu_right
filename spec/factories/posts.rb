FactoryBot.define do
  factory :post do
    user
    name { "たま" }
    body { "まんまるおめめ" }
    post_image { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/cat.png"), "image/png") }
  end
end
