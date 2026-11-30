import asyncio
from pathlib import Path
import edge_tts

OUT = Path("assets/voices")
OUT.mkdir(parents=True, exist_ok=True)

# A warm, friendly English neural voice. These MP3s are bundled in the APK;
# the app does not call a speech service during playback.
VOICE = "en-US-AndrewNeural"
RATE = "-5%"
VOLUME = "+0%"

LESSONS = {
    "api": "Hey, welcome! I'm Caveman. Let's make APIs easy. Imagine you are at a restaurant. You are hungry, but you cannot walk into the kitchen and shout at the chef. You tell the waiter what you want. The waiter carries your request to the kitchen, then brings the food back. An API is like that waiter. Your app asks for something, the API carries the request, and the other program sends an answer. Your app is the customer. The server is the kitchen. The API is the waiter. That's the big idea!",
    "client": "Okay, meet the two main characters. The client is the one asking. Your phone app is usually the client. The server is the one answering. Think of ordering food. You are the client. The restaurant is the server. You place an order, the restaurant prepares it, and sends an answer back. Remember: client asks first, server responds.",
    "methods": "Let's use a shop. GET means, show me the toy. POST means, add a new toy to the shop. PUT means, replace the whole toy description. PATCH means, change just one part, like its colour. DELETE means, remove the toy. Five actions, five useful verbs. Don't memorise blindly. Ask yourself: am I reading, creating, replacing, changing a piece, or deleting?",
    "json": "JSON is just a tidy way to pack information so computers can understand it. Imagine a lunch box with labelled compartments. One space says name, another says price, another says available. Curly braces hold one labelled thing. Square brackets hold a list of things. A product could have a name, a price, and a list of colours. That's JSON: organised information in a predictable shape.",
    "auth": "Imagine a building with a security guard. Authentication is the guard asking, who are you? You show your ID. Authorization is the guard asking, are you allowed into this room? Having an ID does not mean you can enter every room. APIs work the same way. First identify the user, then check what that user is allowed to do. And never trust an ID just because the app sent it.",
    "testing": "Caveman testing time! Imagine a vending machine. First, put in the right money and choose a snack. That's the happy path. Then try too little money. Try pressing a button that does not exist. Try choosing the last snack when the machine is empty. Good API testing checks normal use, wrong input, missing things, edge cases, and permissions. A green success code is not enough. Check that the answer is actually correct!"
}

async def main():
    for lesson_id, text in LESSONS.items():
        path = OUT / f"{lesson_id}.mp3"
        communicate = edge_tts.Communicate(text, VOICE, rate=RATE, volume=VOLUME)
        await communicate.save(str(path))
        print(f"{path}: {path.stat().st_size} bytes")

if __name__ == "__main__":
    asyncio.run(main())
