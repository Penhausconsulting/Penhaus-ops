//
//  PromptCatalog.swift
//  PromptStudio
//

import Foundation

enum PromptCatalog {
    static let models: [String] = [
        "Opus 4.7",
        "Sonnet 4.5",
        "Haiku 3.8",
        "Veo 3 Pro",
        "Sora 2",
        "Runway Gen-4",
        "Kling 2"
    ]

    static let categories: [String] = [
        "Cinematic",
        "Portrait",
        "Animation",
        "Architecture",
        "Product",
        "Surreal"
    ]

    static let seeds: [SeedPrompt] = [
        SeedPrompt(
            title: "Neon Cyberpunk Couple",
            category: "Cinematic",
            model: "Opus 4.7",
            body: """
Cinematic animated scene of a stylish Black couple in a neon cyberpunk city at night. The woman with a large afro and glowing pink LED visor laughs and sways her raised fist subtly to a beat. The man in a black leather jacket and pink visor smiles and gestures with his cybernetic hand, fingers flexing. Both bodies move with slight rhythm, as if vibing to music.

Behind them, the neon skyline pulses — vertical light beams shimmer and shift between teal and magenta, building windows flicker softly, and a distant tower blinks. Volumetric haze drifts through the air. On the table in front, the laptop screen flickers with shifting data, and faint steam rises off the stacks of cash. A subtle lens flare sweeps across the frame.

Camera: slow dolly-in, shallow depth of field, 24fps cinematic. Mood: confident, electric, retro-futuristic. Duration: 5 seconds, seamless loop.
"""
        ),
        SeedPrompt(
            title: "Tokyo Rain Reverie",
            category: "Cinematic",
            model: "Veo 3 Pro",
            body: """
A solitary figure walks beneath a sea of translucent umbrellas in Shinjuku at midnight. Rain falls in soft diagonal sheets, smearing the neon kanji into impressionist brushstrokes of cerulean, marigold, and rose.

The camera tracks beside her at hip height, lens beaded with rain, focusing on the glow of a vending machine reflected in a puddle. Steam rises from a ramen cart, mingling with cigarette smoke. A taxi glides past in silence.

Mood: lonely, glittering, suspended in time. 35mm anamorphic, 24fps. Duration: 8 seconds.
"""
        ),
        SeedPrompt(
            title: "The Cartographer's Hand",
            category: "Portrait",
            model: "Sonnet 4.5",
            body: """
Extreme close-up portrait of an elderly cartographer's hand drawing a coastline by candlelight. The skin is weathered, every wrinkle a tributary; ink pools at the nib of a steel quill.

Warm amber light from a single candle flickers, casting long living shadows across parchment. Dust motes drift through the beam. A magnifying glass rests just out of focus, its rim catching a faint glint.

Style: Vermeer-like chiaroscuro, painterly grain, breath barely audible. Hold for 6 seconds, then a single drop of ink falls.
"""
        ),
        SeedPrompt(
            title: "Brutalist Atrium at Dawn",
            category: "Architecture",
            model: "Sora 2",
            body: """
A vast concrete atrium catches first light. Shafts of pale gold cut through narrow vertical slits, sliding slowly across raw board-formed walls. A single fern in a low planter trembles in the draft.

Camera: locked-off wide, then a patient 30-second push-in toward a single brass elevator door. Audio: distant water, the faint hum of an HVAC system. No people. No music.

Tarkovsky-meets-Tadao-Ando. Long takes, contemplative pacing, 4K, anamorphic flares forbidden.
"""
        ),
        SeedPrompt(
            title: "Honey, Pour & Bloom",
            category: "Product",
            model: "Runway Gen-4",
            body: """
Macro shot: a thick golden ribbon of honey pours in slow motion from a wooden dipper onto a polished black slate. As it pools, it blooms outward in lazy concentric ripples, catching sun like molten amber.

A single bee silhouette passes through the background bokeh. The label, unbranded, faces camera with letterpress texture barely legible.

Style: editorial food cinematography, 120fps captured / 24fps output. Color: warm honey, deep slate, ivory cream. 4 seconds, loopable.
"""
        ),
        SeedPrompt(
            title: "The Whale & the Astronaut",
            category: "Surreal",
            model: "Kling 2",
            body: """
A humpback whale glides in absolute silence through an endless sea of stars. On its back stands a single astronaut, tether trailing behind like seaweed.

The whale sings — a low resonant note that ripples visible waves through nearby nebulae, blooming pink and gold. The astronaut raises a gloved hand to touch a passing planet the size of a grapefruit.

Dreamlike, painterly, Studio Ghibli meets Hubble photograph. 12 seconds, slow drift, no cuts.
"""
        ),
        SeedPrompt(
            title: "Studio Ghibli Morning Cafe",
            category: "Animation",
            model: "Haiku 3.8",
            body: """
Hand-drawn 2D animation, Ghibli style. A small wooden cafe on a hillside in early summer. Wind chimes tink in the breeze; a calico cat stretches across a sunbeam on the porch.

Inside, a young woman pours coffee from a copper kettle. Steam curls in soft graphic spirals. Through the window: terraced rice fields, a single white heron lifting off.

Soft cel-shaded palette, warm cream paper grain, gentle parallax. 10 seconds, looping ambient charm.
"""
        )
    ]
}

struct SeedPrompt {
    let title: String
    let category: String
    let model: String
    let body: String
}
