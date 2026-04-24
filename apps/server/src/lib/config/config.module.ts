import { Module } from '@nestjs/common'
import { ConfigModule as NestConfigModule } from '@nestjs/config'

import appConfig from './app.config.js'

const configModule = NestConfigModule.forRoot({
  load: [appConfig]
})

@Module({
  imports: [configModule]
})
export class ConfigModule {}
