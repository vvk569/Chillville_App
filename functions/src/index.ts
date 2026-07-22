import { onDocumentUpdated } from 'firebase-functions/v2/firestore';
import { initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';

initializeApp();

export const onOrderStatusChange = onDocumentUpdated(
  'orders/{orderId}',
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;
    if (before['status'] === after['status']) return;

    const fcmToken = after['fcmToken'] as string | undefined;
    if (!fcmToken) return;

    const newStatus = after['status'] as string;
    const customerName = (after['customerName'] as string).split(' ')[0];
    const isPickup = after['orderType'] === 'pickup';
    const estimatedMinutes = after['estimatedMinutes'] as number;

    let title = '';
    let body = '';

    switch (newStatus) {
      case 'preparing':
        title = '☕ Order Being Prepared';
        body = `Hi ${customerName}! We're making your order now. Ready in ~${estimatedMinutes} mins.`;
        break;
      case 'ready':
        title = isPickup ? '🎉 Your Order is Ready!' : '🛵 Your Order is On Its Way!';
        body = isPickup
          ? `Come pick it up at 123 Chill Street, Suite A!`
          : `Your order is heading your way. Enjoy!`;
        break;
      case 'completed':
        title = '✅ Order Completed';
        body = `Thanks for visiting Chillville, ${customerName}! See you again soon 😊`;
        break;
      case 'cancelled':
        title = '❌ Order Cancelled';
        body = `Your order was cancelled. Please contact us if you need help.`;
        break;
      default:
        return;
    }

    await getMessaging().send({
      token: fcmToken,
      notification: { title, body },
      android: {
        notification: { sound: 'default', priority: 'high' },
      },
      apns: {
        payload: { aps: { sound: 'default' } },
      },
    });
  }
);
