# frozen_string_literal: true

class ApplicationService
  def self.call(...)
    new(...).call
  end

  def self.model_class
    namespace = module_parent
    raise NotImplementedError, "#{self} must live in a model namespace" if namespace == Object || namespace.name.blank?

    namespace.name.singularize.constantize
  end

  def call
    raise NotImplementedError, "#{self.class}#call"
  end

  def model
    self.class.model_class
  end
end
