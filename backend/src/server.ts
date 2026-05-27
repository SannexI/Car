import { app } from './app';
import { notificationSchedulerService } from './modules/notifications/notification-scheduler.service';

const port = Number(process.env.PORT) || 3000;

const server = app.listen(port, '0.0.0.0', () => {
  console.log('Server is running');
  console.log(`Local: http://localhost:${port}`);
  console.log(`Health: http://localhost:${port}/health`);
  console.log(`Android emulator: http://10.0.2.2:${port}/api`);

  notificationSchedulerService.start();
});

function shutdown(): void {
  notificationSchedulerService.stop();

  server.close(() => {
    console.log('Server stopped');
    process.exit(0);
  });
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);