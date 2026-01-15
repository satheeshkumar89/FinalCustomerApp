enum OrderStatus {
  PENDING,
  CONFIRMED,
  PREPARING,
  READY,
  ASSIGNED,
  REACHED_RESTAURANT,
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
        return 'Being prepared';
      case OrderStatus.READY:
        return 'Food ready';
      case OrderStatus.ASSIGNED:
        return 'Delivery assigned';
      case OrderStatus.REACHED_RESTAURANT:
        return 'Picking up';
      case OrderStatus.PICKED_UP:
        return 'On the way!';
      case OrderStatus.DELIVERED:
        return 'Delivered';
      case OrderStatus.CANCELLED:
        return 'Cancelled';
    }
  }

  static String getStatusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.PENDING:
        return 'Waiting for restaurant confirmation';
      case OrderStatus.CONFIRMED:
        return 'Your order has been confirmed';
      case OrderStatus.PREPARING:
        return 'Restaurant is preparing your delicious food';
      case OrderStatus.READY:
        return 'Your food is ready for pickup';
      case OrderStatus.ASSIGNED:
        return 'Delivery partner assigned';
      case OrderStatus.REACHED_RESTAURANT:
        return 'Delivery partner is picking up your order';
      case OrderStatus.PICKED_UP:
        return 'Order is on the way!';
      case OrderStatus.DELIVERED:
        return 'Enjoy your meal!';
      case OrderStatus.CANCELLED:
        return 'Your order has been cancelled';
    }
  }

  static int getProgressPercentage(OrderStatus status) {
    switch (status) {
      case OrderStatus.PENDING:
        return 10;
      case OrderStatus.CONFIRMED:
        return 25;
      case OrderStatus.PREPARING:
        return 40;
      case OrderStatus.READY:
        return 55;
      case OrderStatus.ASSIGNED:
        return 70;
      case OrderStatus.REACHED_RESTAURANT:
        return 80;
      case OrderStatus.PICKED_UP:
        return 90;
      case OrderStatus.DELIVERED:
        return 100;
      case OrderStatus.CANCELLED:
        return 0;
    }
  }
}
