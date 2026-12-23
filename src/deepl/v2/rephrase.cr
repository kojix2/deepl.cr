require "./rephrase_result"

module DeepL
  class Translator
    def rephrase_text(
      text : (String | Array(String)),
      target_lang = nil,
      writing_style = nil,
      tone = nil,
    ) : Array(RephraseResult)
      text = [text] if text.is_a?(String)

      params = Hash(String, String | Array(String)).new
      params["text"] = text
      params["target_lang"] = target_lang if target_lang
      params["writing_style"] = writing_style if writing_style
      params["tone"] = tone if tone

      response = with_transport_error do
        Crest.post(
          api_url_rephrase,
          form: params,
          headers: http_headers_json,
          json: true,
          handle_errors: false,
          max_redirects: 0,
        )
      end

      handle_response(response)
      parse_rephrase_response(response, text.size)
    end

    def correct_text(
      text : (String | Array(String)),
      target_lang = nil,
    ) : Array(RephraseResult)
      text = [text] if text.is_a?(String)

      params = Hash(String, String | Array(String)).new
      params["text"] = text
      params["target_lang"] = target_lang if target_lang

      response = with_transport_error do
        Crest.post(
          api_url_correct,
          form: params,
          headers: http_headers_json,
          json: true,
          handle_errors: false,
          max_redirects: 0,
        )
      end

      handle_response(response)
      parse_rephrase_response(response, text.size)
    end

    private def api_url_rephrase : String
      api_url("/v2/write/rephrase")
    end

    private def api_url_correct : String
      api_url("/v2/write/correct")
    end

    private def parse_rephrase_response(response : Crest::Response, expected_count : Int32) : Array(RephraseResult)
      parse_result_items(response, "improvements", expected_count).map do |improvement|
        RephraseResult.new(
          detected_source_language: improvement["detected_source_language"].as_s,
          text: improvement["text"].as_s,
          target_language: improvement["target_language"]?.try &.as_s
        )
      end
    end
  end
end
