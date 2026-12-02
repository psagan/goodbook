# frozen_string_literal: true

RSpec.describe ApplicationService do
  describe ".call" do
    let(:service_class) do
      Class.new(described_class) do
        def initialize(value:)
          @value = value
        end

        def call
          @value
        end
      end
    end

    it "builds the service and runs it" do
      expect(service_class.call(value: "ok")).to eq("ok")
    end
  end

  describe "#call" do
    it "raises when a subclass does not implement it" do
      expect { described_class.new.call }.to raise_error(NotImplementedError, "ApplicationService#call")
    end
  end

  describe ".model_class" do
    it "infers the model from the service namespace" do
      stub_const("Readers::ProbeService", Class.new(described_class))

      expect(Readers::ProbeService.model_class).to eq(Reader)
    end

    it "returns that model from an instance" do
      stub_const("Readers::ProbeService", Class.new(described_class))

      expect(Readers::ProbeService.new.model).to eq(Reader)
    end

    it "raises when the service has no model namespace" do
      expect { described_class.model_class }
        .to raise_error(NotImplementedError, "ApplicationService must live in a model namespace")
    end

    it "raises for an anonymous subclass" do
      expect { Class.new(described_class).model_class }
        .to raise_error(NotImplementedError, /must live in a model namespace/)
    end
  end
end
