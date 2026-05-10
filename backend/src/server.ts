import { app } from "./app";


const port = Number(process.env.PORT) || 3000;

app.listen(port, '0.0.0.0', () => {
    console.log('Server is running');
    console.log(`Local: http://localhost:${port}`);
    console.log(`Health: http://localhost:${port}/health`);
    console.log(`Android emulator: http://10.0.2.2:${port}/api`);
});