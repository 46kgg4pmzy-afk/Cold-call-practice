import SwiftUI

enum Personas {
    static let all: [Persona] = [
        Persona(
            id: "mike", name: "Mike Durant", business: "Durant Plumbing", initials: "MD",
            color: Color(red: 0.18, green: 0.44, blue: 0.93),
            greeting: "Durant Plumbing, this is Mike.",
            bio: "Owner and lead plumber, 48. Picks up on a job site. Gets most work by word of mouth and a Google listing his nephew set up. Thinks websites are for big companies. Busy and blunt, not rude for fun. Respects people who get to the point.",
            pitch: 0.85, voiceHint: "male",
            relevant: ["google", "emergency", "after hours", "reviews", "calls", "phone", "search", "near me", "maps", "service area", "water heater", "leak"],
            objections: [
                Objection(key: "who", lines: ["Who is this?", "Sorry, who's calling?", "Yeah, who is this?"]),
                Objection(key: "busy", lines: ["I'm on a job right now, man. What do you need?", "I got about thirty seconds, what is it?", "I'm kinda in the middle of something here."]),
                Objection(key: "noneed", lines: ["Honestly I'm booked out three weeks. I don't need more work.", "I get all my work from word of mouth. Never needed a website.", "People find me fine. I'm not hurting for jobs."]),
                Objection(key: "haveone", lines: ["My nephew put something up on Google for me. That's good enough.", "I got the Google thing already, with the reviews and all."]),
                Objection(key: "price", lines: ["What's something like that run? Because I'm not paying thousands for a website.", "Alright, how much?"]),
                Objection(key: "email", lines: ["Look, just send me something and I'll take a look.", "Text me something, I'll look at it later."])
            ],
            warmLines: ["Huh. Okay, I didn't think about that.", "Yeah, I do lose some of those after-hours calls, I'll give you that.", "Alright, that's actually fair.", "Okay. Keep going."],
            agreeLine: "Alright, call me Thursday around four, I'm usually back at the shop by then. Ten minutes, that's it."
        ),
        Persona(
            id: "linda", name: "Linda Park", business: "Park Family Dental", initials: "LP",
            color: Color(red: 0.12, green: 0.62, blue: 0.42),
            greeting: "Park Family Dental, this is Linda, how can I help you?",
            bio: "Office manager and gatekeeper for Dr. Park. Polite and practiced at brushing off vendors. Their website was built in 2014 and isn't mobile friendly, but they have a guy. Warms up if the caller notices something specific about patients booking online.",
            pitch: 1.1, voiceHint: "female",
            relevant: ["book", "booking", "online", "new patient", "mobile", "phone", "schedule", "insurance", "forms", "reviews", "google", "front desk"],
            objections: [
                Objection(key: "who", lines: ["And what company are you with?", "May I ask what this is regarding?"]),
                Objection(key: "gatekeeper", lines: ["The doctor handles anything like that, and he's with patients all day.", "I'm not really the one who decides on that."]),
                Objection(key: "haveone", lines: ["We already have a website, and we have someone who takes care of it.", "We're pretty happy with what we have, honestly."]),
                Objection(key: "email", lines: ["Why don't you just send an email to the front desk and I'll pass it along.", "If you send me some information I can show it to him."]),
                Objection(key: "busy", lines: ["I have patients checking in, so I can't really talk long.", "I've got the phones going, what is it you need?"])
            ],
            warmLines: ["Mm, we do get a lot of calls just asking for our hours, actually.", "That's true, people do complain about the forms.", "Okay, that's a fair point.", "I mean, I've said the same thing to him."],
            agreeLine: "Okay. He has a gap Wednesday at twelve-thirty. I can put you down for fifteen minutes, but bring examples."
        ),
        Persona(
            id: "tony", name: "Tony Russo", business: "Russo's Pizzeria", initials: "TR",
            color: Color(red: 0.91, green: 0.26, blue: 0.17),
            greeting: "Russo's, pickup or delivery?",
            bio: "Owner of a family pizza shop. Thinks it's a customer at first. Uses Facebook and DoorDash and hates the DoorDash fees. Price-sensitive and impatient during the rush, but friendly.",
            pitch: 0.95, voiceHint: "male",
            relevant: ["doordash", "fees", "commission", "online order", "ordering", "menu", "facebook", "google", "catering", "delivery", "pickup", "phone orders"],
            objections: [
                Objection(key: "who", lines: ["Oh, you're not ordering? What is this?", "Wait, what's this about?"]),
                Objection(key: "busy", lines: ["Hold on. Marco, the oven! Sorry, it's the rush, what do you want?", "I got a line out the door, make it quick."]),
                Objection(key: "haveone", lines: ["We got Facebook and we're on DoorDash. People find us.", "My niece does the Facebook page, it's fine."]),
                Objection(key: "price", lines: ["How much is this gonna cost me?", "Some guy told me he'd do it for three hundred bucks. You cheaper than that?"]),
                Objection(key: "email", lines: ["Leave your number, I'll call you after the rush.", "Just send me something on Facebook."])
            ],
            warmLines: ["DoorDash takes thirty percent, you know that? Thirty!", "Okay, if people could order direct, yeah, that'd help.", "Huh. Alright, I'm listening.", "That's not a bad idea."],
            agreeLine: "Alright, come by Monday afternoon, we're slow then. Bring the stuff and I'll give you a slice."
        ),
        Persona(
            id: "dana", name: "Dana Whitfield", business: "Whitfield Landscaping", initials: "DW",
            color: Color(red: 0.54, green: 0.35, blue: 0.17),
            greeting: "Whitfield Landscaping, Dana speaking.",
            bio: "Co-owner. Got burned two years ago by an agency that took four thousand dollars and delivered a template site nobody visits. Skeptical, asks pointed questions, hates vague promises, respects honesty and specifics.",
            pitch: 1.0, voiceHint: "female",
            relevant: ["photos", "before and after", "portfolio", "quote", "estimate", "google", "reviews", "season", "spring", "commercial", "residential", "results"],
            objections: [
                Objection(key: "who", lines: ["Okay, and who are you with?", "What's this regarding?"]),
                Objection(key: "burned", lines: ["We paid an agency four grand two years ago and got nothing. So, no.", "Every web person says the same thing. Last one burned us."]),
                Objection(key: "proof", lines: ["What can you actually show me? Real results, not promises.", "Do you have examples of businesses like mine?"]),
                Objection(key: "different", lines: ["So what makes you any different from them?", "Why would I trust you over the last guy?"]),
                Objection(key: "price", lines: ["What's it cost, and what exactly do I get for that?", "Ballpark. I'm not doing this dance."])
            ],
            warmLines: ["Okay, that's more honest than the last guy.", "Before and after photos, yeah, people always ask us for those.", "Alright. That's a real answer.", "Fair enough."],
            agreeLine: "Fine. Send me two sites you built and let's do a fifteen minute call Friday morning. If I like what I see, we'll talk."
        ),
        Persona(
            id: "priya", name: "Priya Shah", business: "Bloom Boutique", initials: "PS",
            color: Color(red: 0.69, green: 0.22, blue: 0.61),
            greeting: "Hi, Bloom Boutique!",
            bio: "Owns a small clothing boutique. Friendly and chatty, which makes it easy for callers to ramble. Sells mostly through Instagram DMs. Noncommittal. The real test is getting a concrete next step instead of a vague maybe.",
            pitch: 1.15, voiceHint: "female",
            relevant: ["instagram", "dm", "online store", "shop", "shopify", "checkout", "inventory", "holiday", "new arrivals", "local", "shipping", "sell online"],
            objections: [
                Objection(key: "who", lines: ["Oh, hi! Sorry, who is this?", "Oh! What's this about?"]),
                Objection(key: "haveone", lines: ["Honestly Instagram works really well for us.", "Most of my customers just DM me, it's kind of our thing."]),
                Objection(key: "maybe", lines: ["That sounds cool! Let me think about it.", "Maybe after the holidays? It's so crazy right now."]),
                Objection(key: "price", lines: ["How much do those usually cost? I'm a small shop.", "I don't really have a budget for that right now."]),
                Objection(key: "email", lines: ["Can you email me? I'll look when things calm down.", "Send me your Instagram and I'll check it out!"])
            ],
            warmLines: ["Oh, I do spend hours answering DMs, that's true.", "Ha, okay, you're right about that.", "Hm, I hadn't thought about selling when the shop's closed.", "Okay, tell me more."],
            agreeLine: "Okay, okay. Let's do Tuesday at ten before I open. You can show me what it would look like."
        )
    ]
}
