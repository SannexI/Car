import { AuthTokenResponseDto, UserResponseDto, MessageResponseDto } from "./common.dto";

export type LoginRequestDto = {
    email: string;
    password: string;
  };
  
  export type LoginResponseDto = AuthTokenResponseDto;
  
  export type MeResponseDto = UserResponseDto;
  
  export type UpdateMeRequestDto = {
    username?: string;
    avatarUrl?: string | null;
  };
  
  export type UpdateMeResponseDto = UserResponseDto;
  
  export type ChangePasswordRequestDto = {
    currentPassword: string;
    newPassword: string;
  };
  
  export type ChangePasswordResponseDto = MessageResponseDto;
  
  export type ForgotPasswordRequestDto = {
    email: string;
  };
  
  export type ForgotPasswordResponseDto = MessageResponseDto & {
    devResetToken?: string;
  };
  
  export type ResetPasswordRequestDto = {
    token: string;
    newPassword: string;
  };
  
  export type ResetPasswordResponseDto = MessageResponseDto;
  
  export type LogoutResponseDto = MessageResponseDto;