# テストでは画像を S3 ではなく tmp/ 以下に保存する（本物の S3 に繋がないため）
CarrierWave.configure do |config|
  config.storage = :file
  config.root = Rails.root.join("tmp/spec_uploads")
  config.enable_processing = false
end
PostImageUploader.storage :file

RSpec.configure do |config|
  config.after(:suite) do
    FileUtils.rm_rf(Rails.root.join("tmp/spec_uploads"))
  end
end
