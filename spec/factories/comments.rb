FactoryBot.define do
  factory :comment do
    user
    post
    body { "かわいい" }
  end
end
