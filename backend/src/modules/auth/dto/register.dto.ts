import { AuthTokenResponseDto } from "./common.dto";

export type RegisterRequestDto  = {
    email: string;
    username: string;
    password: string;
};

export type RegisterResponseDto  = AuthTokenResponseDto;