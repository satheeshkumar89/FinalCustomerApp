enum OrderStatus {
  PENDING,
  CONFIRMED,
  PREPARING,
  READY,
  ASSIGNED,
  REACHED_RESTAURANT,
  HANDED_OVER,
  PICKED_UP,
  DELIVERED,
  CANCELLED,
}

class OrderStatusHelper {
  static OrderStatus fromString(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
      case 'NEW':
        return OrderStatus.PENDING;
      case 'CONFIRMED':
      case 'ACCEPTED':
        return OrderStatus.CONFIRMED;
      case 'PREPARING':
      case 'COOKING':
        return OrderStatus.PREPARING;
      case 'READY':
      case 'FOOD_READY':
        return OrderStatus.READY;
      case 'ASSIGNED':
        return OrderStatus.ASSIGNED;
      case 'REACHED_RESTAURANT':
        return OrderStatus.REACHED_RESTAURANT;
      case 'HANDED_OVER':
        return OrderStatus.HANDED_OVER;
      case 'PICKED_UP':
      case 'ON_THE_WAY':
        return OrderStatus.PICKED_UP;
      case 'DELIVERED':
      case 'COMPLETED':
        return OrderStatus.DELIVERED;
      case 'CANCELLED':
      case 'REJECTED':
        return OrderStatus.CANCELLED;
      default:
        return OrderStatus.PENDING;
    }
  }

  static String getStatusTitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.PENDING:
        return 'Waiting for restaurant';
      case OrderStatus.CONFIRMED:
        return 'Order Confirmed';
      case OrderStatus.PREPARING:
        return 'Preparing';
      case OrderStatus.READY:
        return 'Food Ready';
      case OrderStatus.ASSIGNED:
        return 'Partner Assigned';
      case OrderStatus.REACHED_RESTAURANT:
        return 'Partner at Restaurant';
      case OrderStatus.HANDED_OVER:
        return 'Handed Over';
      case OrderStatus.PICKED_UP:
        return 'Out for Delivery';
      case OrderStatus.DELIVERED:
        return 'Delivered';
      case OrderStatus.CANCELLED:
        return 'Cancelled';
    }
  }

  static String getStatusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.PENDING:
        return 'Waiting for restaurant...';
      case OrderStatus.CONFIRMED:
        return 'Order confirmed! 🎉';
      case OrderStatus.PREPARING:
        return 'Chef is preparing your food 👨‍🍳';
      case OrderStatus.READY:
        return 'Food is ready for pickup! 🛍️';
      case OrderStatus.ASSIGNED:
        return 'Partner assigned to your order 🛵';
      case OrderStatus.HANDED_OVER:
        return 'Food handed over to partner.';
      case OrderStatus.REACHED_RESTAURANT:
        return 'Partner is at the restaurant.';
      case OrderStatus.PICKED_UP:
        return 'Partner is on the way! 🛵';
      case OrderStatus.DELIVERED:
        return 'Enjoy your meal! 🍽️';
      case OrderStatus.CANCELLED:
        return 'Your order has been cancelled';
    }
  }

  static int getProgressPercentage(OrderStatus status) {
    switch (status) {
      case OrderStatus.PENDING:
        return 10;
      case OrderStatus.CONFIRMED:
        return 20;
      case OrderStatus.PREPARING:
        return 35;
      case OrderStatus.READY:
        return 50;
      case OrderStatus.ASSIGNED:
        return 65;
      case OrderStatus.HANDED_OVER:
        return 75;
      case OrderStatus.REACHED_RESTAURANT:
        return 85;
      case OrderStatus.PICKED_UP:
        return 95;
      case OrderStatus.DELIVERED:
        return 100;
      case OrderStatus.CANCELLED:
        return 0;
    }
  }
}
