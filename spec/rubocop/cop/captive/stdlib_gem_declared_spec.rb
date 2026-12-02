# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::Captive::StdlibGemDeclared do
  subject(:cop) { described_class.new }

  let(:dependencies) { %w[rails].map { |name| Bundler::Dependency.new(name, ">= 0") } }

  before(:each) do
    allow(Bundler).to receive_message_chain(:definition, :dependencies).and_return(dependencies)
  end

  context "quand la gem n'est pas déclarée" do
    it "signale OpenStruct" do
      expect_offense(<<~RUBY)
        OpenStruct.new(a: 1)
        ^^^^^^^^^^ Captive/StdlibGemDeclared: Déclarer `gem "ostruct"` dans le Gemfile : `OpenStruct` n'est plus dans la stdlib.
      RUBY
    end

    it "signale ::CSV" do
      expect_offense(<<~RUBY)
        ::CSV.parse(data)
        ^^^^^ Captive/StdlibGemDeclared: Déclarer `gem "csv"` dans le Gemfile : `CSV` n'est plus dans la stdlib.
      RUBY
    end

    it "ignore une constante du même nom dans un namespace" do
      expect_no_offenses("Importer::CSV.parse(data)")
    end
  end

  context "quand la gem est déclarée" do
    let(:dependencies) { %w[rails ostruct].map { |name| Bundler::Dependency.new(name, ">= 0") } }

    it "ne signale rien" do
      expect_no_offenses("OpenStruct.new(a: 1)")
    end
  end

  context "quand Bundler n'est pas disponible" do
    before(:each) { allow(Bundler).to receive(:definition).and_raise(Bundler::GemfileNotFound) }

    it "ne signale rien" do
      expect_no_offenses("OpenStruct.new(a: 1)")
    end
  end
end
