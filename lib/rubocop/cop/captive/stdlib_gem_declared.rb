# frozen_string_literal: true

require "rubocop"

module RuboCop
  module Cop
    module Captive
      # Les gems sorties de la stdlib (Ruby ≥ 3.4) doivent être déclarées dans le Gemfile.
      # Sinon elles n'arrivent que par une dépendance transitive, qui peut disparaître
      # lors d'une maintenance du lockfile (ex. oj 3.17.8 ne dépend plus d'ostruct).
      #
      # @example
      #   # bad (Gemfile sans `gem "ostruct"`)
      #   OpenStruct.new(a: 1)
      #
      #   # good (Gemfile avec `gem "ostruct"`)
      #   OpenStruct.new(a: 1)
      class StdlibGemDeclared < RuboCop::Cop::Base
        MSG = "Déclarer `gem \"%<gem>s\"` dans le Gemfile : `%<const>s` n'est plus dans la stdlib."

        GEMS = {
          OpenStruct: "ostruct",
          CSV: "csv",
          BigDecimal: "bigdecimal",
          Base64: "base64",
          Observable: "observer",
          DRb: "drb",
          NKF: "nkf",
          Benchmark: "benchmark",
        }.freeze

        def on_const(node)
          return unless node.namespace.nil? || node.namespace.cbase_type?

          gem = GEMS[node.short_name]
          return if gem.nil? || declared_gems.nil? || declared_gems.include?(gem)

          add_offense(node, message: format(MSG, gem:, const: node.short_name))
        end

        private

        # shortcut: lit les dépendances directes du Bundler courant ; hors `bundle exec`, le cop ne dit rien
        def declared_gems
          @declared_gems ||= ::Bundler.definition.dependencies.map(&:name)
        rescue StandardError
          nil
        end
      end
    end
  end
end
