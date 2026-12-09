use std::sync::Arc;

/// The host suffix of Google's image servers, where Google profile pictures live.
const GOOGLE_HOST_SUFFIX: &str = ".googleusercontent.com";

/// The hosts a profile picture URL may point to: Google's image servers and the Zitadel
/// instance users sign in with, which may serve the picture itself. Other users' apps load the
/// picture, so it may not point anywhere else (decision 0055).
#[derive(Clone)]
pub struct PictureHosts {
    issuer_host: Arc<str>,
}

impl PictureHosts {
    /// `issuer` is the Zitadel issuer URL, e.g. `https://auth.project101.tech`.
    pub fn new(issuer: &str) -> Self {
        let host = reqwest::Url::parse(issuer)
            .ok()
            .and_then(|url| url.host_str().map(str::to_owned))
            .expect("AUTH_ISSUER must be a URL with a host");
        Self { issuer_host: host.into() }
    }

    /// Whether a picture may be loaded from this host.
    pub fn allows(&self, host: &str) -> bool {
        host.ends_with(GOOGLE_HOST_SUFFIX) || host == &*self.issuer_host
    }
}
