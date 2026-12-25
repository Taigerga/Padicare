import { Body, Controller, Get, Param, Patch, UseGuards } from '@nestjs/common';
import { JwtAccessGuard } from '../../common/guards/jwt-access.guard.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { CurrentUser } from '../../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../../common/decorators/current-user.decorator.js';
import { UsersService } from './users.service.js';

class UpdateRoleDto {
  role!: 'USER' | 'ADMIN';
}

@Controller('users')
@UseGuards(JwtAccessGuard)
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  async me(@CurrentUser() user: AuthUser) {
    const found = await this.usersService.findById(user.userId);
    if (!found) {
      return { success: false, message: 'User not found' };
    }
    return { success: true, data: this.usersService.sanitize(found) };
  }

  @UseGuards(RolesGuard)
  @Roles('ADMIN')
  @Get()
  async list() {
    return { success: true, data: await this.usersService.list() };
  }

  @UseGuards(RolesGuard)
  @Roles('ADMIN')
  @Patch(':id/role')
  async updateRole(@Param('id') id: string, @Body() body: UpdateRoleDto) {
    const role = body.role === 'ADMIN' ? 'ADMIN' : 'USER';
    return { success: true, data: await this.usersService.updateRole(id, role) };
  }
}
