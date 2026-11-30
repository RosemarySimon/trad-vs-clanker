# Team Trad vs Team Clanker

Seven debates from [The Growth Podcast with Aakash Gupta](https://www.news.aakashg.com), staged as a tug of war. A lab and a westie pull for the traditional answer, robo-dogs pull for the AI-forward one, and every guest's podium stands where their own words put them. Visitors pick a side on each question, build a scorecard to share, and see whether the readers agree with the guests.

- 38 quotes from 166 episode transcripts, each matched word for word and linked to its moment on YouTube
- A guests' ribbon (where the guests stand on average) and a readers' ribbon (where the votes stand)
- Anonymous voting: one vote per browser per question, changeable anytime
- An audit of every episode: the Guests ribbon and the ends-of-the-rope count use all 129 guest positions found across the 166 transcripts, not only the quotes on stage. Methods and caveats: https://claude.ai/artifact/8nboV1zJmybQqUos8Sopg9
- A polarization check: what share of guests stand at the ends of the rope, compared with the share of readers who pick Full trad or Full clanker

Transcripts: [aakashg/growth-podcast-transcripts](https://github.com/aakashg/growth-podcast-transcripts). Quotes are from machine-generated transcripts, so check the audio before quoting anyone publicly.

---

## Setup (about 15 minutes)

You need a free GitHub account and a free Supabase account. The page is one file, `index.html`. The votes live in Supabase.

### 1. Create the database

1. Go to [supabase.com](https://supabase.com), sign in and click **New project**. Any name works, for example `trad-vs-clanker`. Pick a region near most of your readers and save the database password somewhere safe (you won't need it for this).
2. When the project is ready, open **SQL Editor** in the left sidebar, click **New query**, paste the whole of `supabase.sql`, and click **Run**. You should see "Success. No rows returned."

### 2. Connect the page to the database

1. In Supabase, open **Project Settings > API Keys**.
2. Copy the **Project URL** (it looks like `https://abcdefgh.supabase.co`; you can also find it under **Project Settings > Data API**).
3. Copy the **publishable key** (it starts with `sb_publishable_`). Older projects show an **anon public** key instead; that works too.
4. Open `index.html`, find these two lines near the top of the script, and paste your values between the quotes:

   ```js
   const SUPABASE_URL='https://abcdefgh.supabase.co';
   const SUPABASE_KEY='sb_publishable_...';
   ```

These two values are meant to be public. Visitors can only call the two voting functions; they can't read or edit the votes table. **Never** paste the secret key (`sb_secret_...`) or the `service_role` key into the page.

### 3. Publish on GitHub Pages

1. On GitHub, click **New repository**. Name it, for example `trad-vs-clanker`, make it **Public**, and create it.
2. Click **Add file > Upload files**, drag in `index.html`, `supabase.sql` and `README.md`, and click **Commit changes**.
3. Open **Settings > Pages**. Under **Build and deployment**, set **Source** to **Deploy from a branch**, choose **main** and **/ (root)**, and click **Save**.
4. After a minute or two, the page is live at `https://YOUR-NAME.github.io/trad-vs-clanker/`.

### 4. Test it

1. Open the live page on your phone and vote on a question. The line under the buttons should say "Readers so far: … (1 vote)" and a black **Readers** ribbon should appear on the rope.
2. Change your vote, then clear it, and check the count updates.
3. Ask a friend to vote and wait up to 30 seconds (the page refreshes the count while it's open).
4. Before launch, clear your test votes: in Supabase's SQL Editor, run `truncate public.votes;`

### 5. Add your share image (optional)

Export a 1200×630 PNG as `share.png`, upload it to the repo, then in `index.html` uncomment the two lines under "add your share image" and replace `YOUR-NAME` with your GitHub username.

---

## If something's off

- **"Live votes can't load right now."** Check that the Project URL has no typo and that you ran `supabase.sql`. In your browser's developer console, a 404 means the functions weren't created; a 401 means the key is wrong.
- **The page works but shows no reader line.** One or both config values are still empty.
- **Someone is stuffing votes.** One vote per browser is easy to get around by clearing the browser. If it becomes a problem, add a free bot check such as Cloudflare Turnstile, or check the totals and reset with `truncate public.votes;`.

## Credits

Quotes and episodes: The Growth Podcast with Aakash Gupta. Built for the Product Growth transcripts contest.
