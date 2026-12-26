#if Service
    import Google_Identity
    import IETF_RFC_6750
    import Time

    extension Google.Identity.Service.Session {
        struct Held {
            let bearer: IETF.RFC.`6750`.Bearer
            let end: Time.Instant
        }
    }
#endif
