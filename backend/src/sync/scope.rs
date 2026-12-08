use uuid::Uuid;

/// Who can see a synced record (decision 0024). Versions are ordered within a scope, not across
/// scopes. The order of the variants is the order in which their locks are taken.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum ScopeKind {
    /// Records every user sees.
    Shared,
    /// Records only their user sees.
    User,
}

impl ScopeKind {
    pub const ALL: [ScopeKind; 2] = [ScopeKind::Shared, ScopeKind::User];

    /// Name of the scope kind in the feed cursor.
    pub fn name(self) -> &'static str {
        match self {
            ScopeKind::Shared => "shared",
            ScopeKind::User => "user",
        }
    }

    /// The kind with this cursor name.
    pub fn from_name(name: &str) -> Option<Self> {
        Self::ALL.into_iter().find(|kind| kind.name() == name)
    }

    /// The scope as stored in `sync_changes.scope`, for this user.
    pub fn key(self, user_id: Uuid) -> String {
        match self {
            ScopeKind::Shared => "shared".to_owned(),
            ScopeKind::User => format!("user:{user_id}"),
        }
    }
}
