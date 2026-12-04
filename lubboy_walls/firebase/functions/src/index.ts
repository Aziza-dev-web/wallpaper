import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { google } from "googleapis";
import * as crypto from "crypto";

admin.initializeApp();
const db = admin.firestore();
const bucket = admin.storage().bucket();

const ANDROID_PACKAGE_NAME = "uz.lubboy.walls";

export const getPremiumWallpaperUrl = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Avval tizimga kiring.");
  }

  const uid = request.auth.uid;
  const wallpaperId = request.data.wallpaperId as string;
  if (!wallpaperId) {
    throw new HttpsError("invalid-argument", "wallpaperId kiritilmadi.");
  }

  const userDoc = await db.collection("users").doc(uid).get();
  const userData = userDoc.data();
  const isPro = userData?.isPro === true;
  const expiresAt = userData?.proExpiresAt?.toDate() as Date | undefined;

  if (!isPro || (expiresAt && expiresAt.getTime() < Date.now())) {
    throw new HttpsError("permission-denied", "Aktiv PRO obuna talab qilinadi.");
  }

  const wallDoc = await db.collection("wallpapers").doc(wallpaperId).get();
  if (!wallDoc.exists) {
    throw new HttpsError("not-found", "Rasm topilmadi.");
  }

  const storagePath = wallDoc.data()?.storagePath as string;
  const [signedUrl] = await bucket.file(storagePath).getSignedUrl({
    action: "read",
    expires: Date.now() + 15 * 60 * 1000,
  });

  return { url: signedUrl };
});

export const verifyGooglePlayPurchase = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Avval tizimga kiring.");
  }

  const { productId, purchaseToken, isSubscription } = request.data as {
    productId: string;
    purchaseToken: string;
    isSubscription: boolean;
  };

  if (!productId || !purchaseToken) {
    throw new HttpsError("invalid-argument", "Xarid ma'lumotlari to'liq emas.");
  }

  const auth = new google.auth.GoogleAuth({
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const androidPublisher = google.androidpublisher({ version: "v3", auth });

  let isValid = false;
  let expiresAt: admin.firestore.Timestamp | null = null;

  if (isSubscription) {
    const res = await androidPublisher.purchases.subscriptions.get({
      packageName: ANDROID_PACKAGE_NAME,
      subscriptionId: productId,
      token: purchaseToken,
    });
    const expiryMs = Number(res.data.expiryTimeMillis || 0);
    isValid = expiryMs > Date.now() && res.data.paymentState === 1;
    if (isValid) {
      expiresAt = admin.firestore.Timestamp.fromMillis(expiryMs);
    }
  } else {
    const res = await androidPublisher.purchases.products.get({
      packageName: ANDROID_PACKAGE_NAME,
      productId,
      token: purchaseToken,
    });
    isValid = res.data.purchaseState === 0;
  }

  if (!isValid) {
    throw new HttpsError(
      "permission-denied",
      "Xarid Google Play tomonidan tasdiqlanmadi."
    );
  }

  const uid = request.auth.uid;
  const tokenHash = crypto
    .createHash("sha256")
    .update(purchaseToken)
    .digest("hex");

  await db.collection("purchases").doc(tokenHash).set({
    uid,
    productId,
    purchaseToken,
    status: "active",
    expiresAt,
    verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await db.collection("users").doc(uid).set(
    {
      isPro: true,
      planType: isSubscription ? productId : "lifetime",
      proExpiresAt: expiresAt,
    },
    { merge: true }
  );

  return { verified: true, isPro: true };
});

export const sendNewCollectionPush = onCall(async (request) => {
  if (request.auth?.token.admin !== true) {
    throw new HttpsError("permission-denied", "Faqat admin ruxsatiga ega.");
  }

  const { title, body } = request.data as { title: string; body: string };
  await admin.messaging().send({
    topic: "new_collections",
    notification: { title, body },
  });

  return { sent: true };
});
