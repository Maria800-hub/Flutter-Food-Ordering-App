const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

exports.onOrderStatusChange = functions.firestore
  .document('orders/{orderId}')
  .onUpdate(async (change, context) => {
    const beforeData = change.before.data();
    const afterData = change.after.data();

    const beforeStatus = beforeData?.status || 'pending';
    const afterStatus = afterData?.status || 'pending';

    if (beforeStatus === afterStatus) {
      return null;
    }

    console.log(`?? Order ${context.params.orderId}: ${beforeStatus} ? ${afterStatus}`);

    const userId = afterData?.userId;
    if (!userId) {
      console.log('? No userId found');
      return null;
    }

    const userDoc = await admin.firestore()
      .collection('users')
      .doc(userId)
      .get();

    if (!userDoc.exists) {
      console.log(`? User ${userId} not found`);
      return null;
    }

    const userData = userDoc.data();
    const fcmToken = userData?.fcmToken;

    if (!fcmToken) {
      console.log(`?? No FCM token for user ${userId}`);
      return null;
    }

    let title, body;
    switch (afterStatus) {
      case 'preparing':
        title = '?? Order Being Prepared!';
        body = 'Your order is now being prepared by the restaurant.';
        break;
      case 'out_for_delivery':
        title = '?? Order Out for Delivery!';
        body = 'Your rider is on the way with your order.';
        break;
      case 'delivered':
        title = '?? Order Delivered!';
        body = 'Your order has been delivered. Enjoy your meal!';
        break;
      case 'cancelled':
        title = '? Order Cancelled';
        body = 'Your order has been cancelled.';
        break;
      default:
        title = '?? Order Updated';
        body = `Your order status: ${afterStatus}`;
    }

    const payload = {
      notification: {
        title: title,
        body: body,
      },
      data: {
        orderId: context.params.orderId,
        status: afterStatus,
        clickAction: 'FLUTTER_NOTIFICATION_CLICK',
      },
      token: fcmToken,
      android: {
        priority: 'high',
        notification: {
          sound: 'default',
          channelId: 'foodrush_orders',
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
            badge: 1,
          },
        },
      },
    };

    try {
      await admin.messaging().send(payload);
      console.log(`? Notification sent to ${userId}`);
    } catch (error) {
      console.error(`? Failed to send: ${error}`);
    }

    return null;
  });
