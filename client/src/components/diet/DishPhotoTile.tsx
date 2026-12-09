import { useEffect, useState } from "react";
import { Utensils } from "lucide-react";
import { resolveAssetUrl } from "../../api";

const TINTS = ["tint-peach", "tint-mint", "tint-blue", "tint-sand"] as const;

export function getDishTintClass(seed: string): string {
  let hash = 0;
  for (let i = 0; i < seed.length; i++) {
    hash = (hash * 31 + seed.charCodeAt(i)) >>> 0;
  }
  return TINTS[hash % TINTS.length];
}

export function DishPhotoTile({
  imageUrl,
  alt,
  seed,
  size = "sm",
  className = "",
}: {
  imageUrl: string | null | undefined;
  alt: string;
  seed: string;
  size?: "sm" | "md" | "lg" | "grid";
  className?: string;
}) {
  const resolvedUrl = resolveAssetUrl(imageUrl);
  const [failed, setFailed] = useState(false);
  const tintClass = getDishTintClass(seed);

  useEffect(() => {
    setFailed(false);
  }, [resolvedUrl]);

  return (
    <span className={`diet-photo-tile diet-photo-${size} ${tintClass} ${className}`.trim()}>
      {resolvedUrl && !failed ? (
        <img
          src={resolvedUrl}
          alt={alt}
          loading="lazy"
          decoding="async"
          onError={() => setFailed(true)}
        />
      ) : (
        <span className="diet-photo-plate" aria-hidden="true">
          <Utensils size={size === "lg" ? 20 : 15} />
        </span>
      )}
    </span>
  );
}
