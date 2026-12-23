require "./text_result"

module DeepL
  class Translator
    # `enable_beta_languages` is retained for API compatibility only; DeepL
    # documents that it has no effect.
    def translate_text(
      text : (String | Array(String)),
      target_lang,
      source_lang = nil,
      context = nil,
      enable_beta_languages : Bool? = nil,
      custom_instructions : Array(String)? = nil,
      show_billed_characters : Bool? = nil,
      split_sentences = nil,
      preserve_formatting : Bool? = nil,
      formality = nil,
      glossary_id = nil,
      glossary_name = nil,
      tag_handling = nil,
      outline_detection : Bool? = nil,
      non_splitting_tags : Array(String)? = nil,
      splitting_tags : Array(String)? = nil,
      ignore_tags : Array(String)? = nil,
      model_type = nil,
      style_id = nil,
      tag_handling_version = nil,
      translation_memory_id = nil,
      translation_memory_threshold : Int32? = nil,
      glossary_ids : Array(String)? = nil,
      reporting_tag : String? = nil,
    ) : Array(TextResult)
      validate_glossary_ids(glossary_ids, glossary_id, glossary_name)
      validate_reporting_tag(reporting_tag)

      if glossary_name
        glossary_id ||= find_multilingual_glossary_by_name(glossary_name).glossary_id
      end

      text = [text] if text.is_a?(String)

      params = {
        "text"                         => text,
        "target_lang"                  => target_lang,
        "source_lang"                  => source_lang,
        "formality"                    => formality,
        "glossary_id"                  => glossary_id,
        "glossary_ids"                 => glossary_ids,
        "context"                      => context,
        "enable_beta_languages"        => enable_beta_languages,
        "custom_instructions"          => custom_instructions,
        "show_billed_characters"       => show_billed_characters,
        "split_sentences"              => split_sentences,
        "preserve_formatting"          => preserve_formatting,
        "tag_handling"                 => tag_handling,
        "outline_detection"            => outline_detection,
        "non_splitting_tags"           => non_splitting_tags,
        "splitting_tags"               => splitting_tags,
        "ignore_tags"                  => ignore_tags,
        "model_type"                   => model_type,
        "style_id"                     => style_id,
        "tag_handling_version"         => tag_handling_version,
        "translation_memory_id"        => translation_memory_id,
        "translation_memory_threshold" => translation_memory_threshold,
      }.compact!

      response = with_transport_error do
        Crest.post(
          api_url_translate,
          form: params,
          headers: http_headers_json(reporting_tag),
          json: true,
          handle_errors: false,
          max_redirects: 0,
        )
      end

      handle_response(response)
      parse_translate_text_response(response, text.size)
    end

    private def parse_translate_text_response(response : Crest::Response, expected_count : Int32) : Array(TextResult)
      parse_result_items(response, "translations", expected_count).map do |translation|
        TextResult.new(
          text: translation["text"].as_s,
          detected_source_language: translation["detected_source_language"].as_s,
          billed_characters: translation["billed_characters"]?.try &.as_i64,
          model_type_used: translation["model_type_used"]?.try &.as_s
        )
      end
    end
  end
end
