require 'shopify_liquid_simulator'
require 'liquid'

module ShopifyLiquidTestHelper
  # {% schema %}, {% stylesheet %} and {% javascript %} in a section file output nothing in place.
  class SectionBlock < Liquid::Raw
    def render_to_output_buffer(_context, output)
      output
    end
  end

  class << self
    attr_accessor :snippets_dir
    attr_reader :theme_dir
    attr_writer :snippet_provider

    def theme_dir=(dir)
      @theme_dir = dir
      @snippets_dir = File.join(dir, 'snippets')
    end

    def parse_liquid_file(template_name)
      Liquid::Template.parse(File.read(File.expand_path(template_name, theme_dir)))
    end

    def register_custom_tags
      ShopifyLiquidSimulator.register_tags
      ShopifyLiquidSimulator::Render.snippet_provider = method(:get_snippet)
      environment = Liquid::Environment.default
      %w[schema stylesheet javascript].each do |tag|
        environment.register_tag(tag, SectionBlock) unless environment.tag_for_name(tag)
      end
    end

    def register_snippet(name, content)
      snippets[name] = content
    end

    def get_snippet(name)
      snippet_provider.call(name)
    end

    def reset_snippets
      Thread.current[:snippets] = {}
    end

    def snippet_provider
      @snippet_provider ||= method(:default_snippet_provider)
    end

    private

    def snippets
      Thread.current[:snippets] ||= {}
    end

    def default_snippet_provider(name)
      snippets[name] || load_snippet(name)
    end

    def load_snippet(name)
      snippet_path = File.join(snippets_dir || 'snippets', "#{name}.liquid")
      if File.exist?(snippet_path)
        File.read(snippet_path)
      else
        puts "Snippet not found: #{snippet_path}"
        nil
      end
    end
  end

  @snippets_dir = 'snippets'
end

require 'shopify_liquid_test_helper/integration' if defined?(RSpec)
