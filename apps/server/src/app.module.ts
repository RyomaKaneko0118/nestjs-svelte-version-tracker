import { Module } from '@nestjs/common'
import { ConfigModule } from '@lib/config/config.module'

const libModules = [
  ConfigModule
]

@Module({
  imports: [
    ...libModules,
  ]
})
export class AppModule {}
