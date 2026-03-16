import { LegalPage } from "@/components/legal-page";
import { siteConfig } from "@/lib/site-config";

export default function PrivacyPage() {
  return (
    <LegalPage
      eyebrow="Privacy policy"
      title="Privacy for CursorTalk"
      summary="CursorTalk is a local-first product. Your voice stays on your Mac and is not sent to the cloud for transcription."
      updatedLabel="Last updated: March 15, 2026"
    >
      <section className="legal-section">
        <h2>1. Data controller / operator</h2>
        <p>
          CursorTalk is operated by {siteConfig.creatorHandle}. Public
          development information is available on{" "}
          <a href={siteConfig.githubUrl} target="_blank" rel="noreferrer">
            GitHub
          </a>.
        </p>
      </section>

      <section className="legal-section">
        <h2>2. Local-first product principle</h2>
        <p>
          CursorTalk processes spoken audio locally on your Mac. We do not send
          your voice recordings or transcribed text to our servers for cloud
          transcription.
        </p>
      </section>

      <section className="legal-section">
        <h2>3. Voice data</h2>
        <p>
          Your spoken audio is processed on-device during normal use. Your voice
          data is not uploaded to our cloud and is not stored by us as part of
          the transcription process.
        </p>
      </section>

      <section className="legal-section">
        <h2>4. Temporary local files</h2>
        <p>
          During recording, CursorTalk may create a temporary local audio file
          on your Mac so it can complete transcription. That temporary file is
          used only for local processing and is deleted automatically after
          transcription finishes.
        </p>
      </section>

      <section className="legal-section">
        <h2>5. Website and payment data</h2>
        <p>
          If you visit the website, your hosting provider may generate basic
          delivery or server logs. If you buy CursorTalk, Paddle may process
          billing and transaction information such as your email address,
          payment details, and purchase records.
        </p>
      </section>

      <section className="legal-section">
        <h2>6. Retention</h2>
        <p>
          We do not retain your voice recordings or transcribed text on our
          servers as part of normal app use. Website logs, billing records, and
          support emails may be retained for operational, legal, and support
          purposes.
        </p>
      </section>

      <section className="legal-section">
        <h2>7. Your choices</h2>
        <p>
          You can request billing help or privacy-related assistance by
          contacting{" "}
          <a href={`mailto:${siteConfig.supportEmail}`}>{siteConfig.supportEmail}</a>.
        </p>
      </section>
    </LegalPage>
  );
}
