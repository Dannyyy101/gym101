use std::collections::BTreeMap;

use super::scope::ScopeKind;

/// Read position of the feed: the highest version seen per scope kind (decision 0024). Written
/// as text like `shared:12,user:34`; clients treat it as opaque.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Cursor(BTreeMap<ScopeKind, i64>);

impl Cursor {
    /// Reads a cursor written by `to_text`. The empty text is the start of the feed.
    pub fn parse(text: &str) -> Option<Self> {
        let mut positions = BTreeMap::new();
        for part in text.split(',').filter(|part| !part.is_empty()) {
            let (name, version) = part.split_once(':')?;
            let version: i64 = version.parse().ok().filter(|version| *version >= 0)?;
            positions.insert(ScopeKind::from_name(name)?, version);
        }
        Some(Self(positions))
    }

    /// The highest version seen in a scope kind, 0 if none.
    pub fn position(&self, kind: ScopeKind) -> i64 {
        self.0.get(&kind).copied().unwrap_or(0)
    }

    /// Moves the position of a scope kind forward to `version`.
    pub fn advance(&mut self, kind: ScopeKind, version: i64) {
        let position = self.0.entry(kind).or_insert(0);
        *position = (*position).max(version);
    }

    pub fn to_text(&self) -> String {
        self.0
            .iter()
            .map(|(kind, version)| format!("{}:{version}", kind.name()))
            .collect::<Vec<_>>()
            .join(",")
    }
}
