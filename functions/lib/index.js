"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onOrderStatusChange = void 0;
const firestore_1 = require("firebase-functions/v2/firestore");
const app_1 = require("firebase-admin/app");
const messaging_1 = require("firebase-admin/messaging");
(0, app_1.initializeApp)();
exports.onOrderStatusChange = (0, firestore_1.onDocumentUpdated)('orders/{orderId}', async (event) => {
    var _a, _b;
    const before = (_a = event.data) === null || _a === void 0 ? void 0 : _a.before.data();
    const after = (_b = event.data) === null || _b === void 0 ? void 0 : _b.after.data();
    if (!before || !after)
        return;
    if (before['status'] === after['status'])
        return;
    const fcmToken = after['fcmToken'];
    if (!fcmToken)
        return;
    const newStatus = after['status'];
    const customerName = after['customerName'].split(' ')[0];
    const isPickup = after['orderType'] === 'pickup';
    const estimatedMinutes = after['estimatedMinutes'];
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
    await (0, messaging_1.getMessaging)().send({
        token: fcmToken,
        notification: { title, body },
        android: {
            notification: { sound: 'default', priority: 'high' },
        },
        apns: {
            payload: { aps: { sound: 'default' } },
        },
    });
});
//# sourceMappingURL=index.js.map