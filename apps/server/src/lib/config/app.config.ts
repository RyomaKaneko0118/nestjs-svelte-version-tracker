import { registerAs } from '@nestjs/config'

export default registerAs('app', () => ({
  env: process.env.NODE_ENV || 'development',
  debug: process.env.NODE_ENV === 'development',
  port: parseInt(process.env.HTTP_SERVER_PORT as string, 10)
}))
