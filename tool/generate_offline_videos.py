from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import subprocess
import imageio_ffmpeg

OUT = Path("assets/videos")
OUT.mkdir(parents=True, exist_ok=True)
W, H = 540, 960
BG = (15, 17, 30)
PURPLE = (170, 145, 255)
WHITE = (245, 245, 250)
MUTED = (185, 190, 210)
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

COURSES = {
 "api_basics": [
  ("API BASICS", "How apps talk to each other", "An API is a contract: one program asks another program to do something or share data."),
  ("THE PLAYERS", "Client → Server → Database", "Your app is the client. It sends a request. The server handles it and may read or write a database."),
  ("THE REQUEST", "Method + URL + Headers + Body", "The method says what you want. The URL says where. Headers add context. The body carries data when needed."),
  ("THE RESPONSE", "Status + Headers + Body", "The server answers with a status code, metadata, and often JSON data."),
  ("TRY THIS", "Open API Lab", "Send GET https://jsonplaceholder.typicode.com/posts/1. Inspect the status, response headers, and JSON body.")
 ],
 "http_methods": [
  ("HTTP METHODS", "Choose the right action", "HTTP methods describe the intent of a request. They are not interchangeable."),
  ("GET", "Read a resource", "GET asks the server to return a representation. It should not change server state."),
  ("POST", "Submit or create", "POST sends data for the server to process. It is commonly used to create a resource."),
  ("PUT & PATCH", "Replace vs change", "PUT usually replaces a resource representation. PATCH applies a partial modification."),
  ("DELETE", "Remove a resource", "DELETE asks the server to remove the identified resource. Check the response and resulting state.")
 ],
 "json_rest": [
  ("JSON", "A common data format", "JSON uses objects, arrays, strings, numbers, booleans, and null. Property names and strings use double quotes."),
  ("OBJECT", "Named values", "An object groups values by key: { name: 'Mug', price: 12.5 } is the idea; valid JSON uses double quotes."),
  ("ARRAY", "A list of values", "An array is ordered: products can be represented as a list of product objects."),
  ("REST", "Resources have URLs", "Use nouns such as /products and /orders. Use HTTP methods to express the operation."),
  ("DESIGN", "Make it predictable", "Use consistent naming, status codes, pagination, validation, and versioning rules.")
 ],
 "auth_security": [
  ("AUTH & SECURITY", "Identity is not permission", "Authentication asks who you are. Authorization asks what you may do."),
  ("BEARER TOKEN", "A credential", "A bearer token grants access to whoever holds it. Keep it secret and send it over HTTPS."),
  ("JWT", "Signed does not mean hidden", "A signed JWT payload is usually readable. Validate signature, issuer, audience, expiry, and allowed algorithm."),
  ("OBJECT ACCESS", "Check every record", "Never trust an ID from the client. Verify the signed-in user is allowed to access that exact object."),
  ("SAFE DEFAULTS", "Limit and validate", "Validate inputs, rate-limit expensive actions, avoid leaking stack traces, and never log credentials.")
 ],
 "api_testing": [
  ("API TESTING", "Test more than 200 OK", "A passing request must have the right status, headers, body, and side effects."),
  ("HAPPY PATH", "Valid input", "Check normal successful flows and verify returned values, not just the status."),
  ("NEGATIVE PATH", "Invalid input", "Try missing fields, wrong types, invalid tokens, unknown IDs, and forbidden actions."),
  ("BOUNDARIES", "Test the edges", "Try minimum, maximum, just below, and just above allowed values."),
  ("REGRESSION", "Keep it working", "Automate repeatable checks so a change does not silently break existing behavior.")
 ]
}

def fit_font(draw, text, max_width, start=38, bold=True):
    path = BOLD if bold else FONT
    for size in range(start, 18, -1):
        f = ImageFont.truetype(path, size)
        if draw.textbbox((0,0), text, font=f)[2] <= max_width:
            return f
    return ImageFont.truetype(path, 18)

def wrap(draw, text, font, max_width):
    words, lines, line = text.split(), [], ""
    for word in words:
        candidate = (line + " " + word).strip()
        if draw.textbbox((0,0), candidate, font=font)[2] <= max_width:
            line = candidate
        else:
            if line: lines.append(line)
            line = word
    if line: lines.append(line)
    return lines

def make_slide(section, title, body, index, total):
    im = Image.new("RGB", (W,H), BG)
    d = ImageDraw.Draw(im)
    # Decorative progress rail and lesson marker
    d.rounded_rectangle((36,48,W-36,58), radius=5, fill=(48,48,68))
    d.rounded_rectangle((36,48,36+int((W-72)*(index+1)/total),58), radius=5, fill=PURPLE)
    d.text((42,105), "API ACADEMY  /  OFFLINE VIDEO", font=ImageFont.truetype(BOLD,15), fill=PURPLE)
    d.rounded_rectangle((40,190,W-40,410), radius=28, fill=(35,32,58), outline=(86,72,130), width=2)
    sf=fit_font(d,section,W-100,30)
    d.text((65,255),section,font=sf,fill=PURPLE)
    tf=fit_font(d,title,W-100,38)
    d.multiline_text((42,470),"\n".join(wrap(d,title,tf,W-84)),font=tf,fill=WHITE,spacing=12)
    bf=ImageFont.truetype(FONT,24)
    lines=wrap(d,body,bf,W-90)
    d.multiline_text((44,610),"\n".join(lines),font=bf,fill=MUTED,spacing=14)
    d.text((44,H-95),f"LESSON {index+1} OF {total}",font=ImageFont.truetype(BOLD,16),fill=(145,145,170))
    return im

ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
for name, slides in COURSES.items():
    frames=[]
    for i,(section,title,body) in enumerate(slides):
        frame=make_slide(section,title,body,i,len(slides))
        frames.extend([frame]*45)  # 3 seconds per slide at 15 fps
    raw=OUT/f"{name}.rgb"
    with raw.open("wb") as f:
        for frame in frames: f.write(frame.tobytes())
    target=OUT/f"{name}.mp4"
    cmd=[ffmpeg,"-y","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r","15","-i",str(raw),"-an","-c:v","libx264","-preset","veryfast","-crf","30","-pix_fmt","yuv420p","-movflags","+faststart",str(target)]
    subprocess.run(cmd,check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    raw.unlink()
    print(f"{target}: {target.stat().st_size} bytes")
