# AWS Rekognition を本物に問い合わせず、決まったラベルを返すようにする。
# aws-sdk の stub_responses 機能を使うので、アプリのコードは変更しない。
#
#   stub_rekognition_labels("Cat", "Animal")  # 動物の写真として判定される
#   stub_rekognition_labels("Person")          # 人間が写っている判定
module RekognitionHelper
  def stub_rekognition_labels(*names)
    Aws.config[:rekognition] = {
      stub_responses: {
        detect_labels: { labels: names.map { |name| { name: name, confidence: 99.0 } } }
      }
    }
  end
end

RSpec.configure do |config|
  config.include RekognitionHelper
  config.before { stub_rekognition_labels("Cat", "Animal") }
  config.after { Aws.config.delete(:rekognition) }
end
