use crate::error::ApiError;

/// The canonical form of a single emoji, e.g. "❤️" for "❤". Skin tones are kept. Fails if the
/// text is not exactly one emoji.
pub fn canonical_emoji(text: &str) -> Result<&'static str, ApiError> {
    emojis::get(text)
        .map(|emoji| emoji.as_str())
        .ok_or_else(|| ApiError::Invalid("emoji must be exactly one emoji".to_owned()))
}
