export type PublicUserDto = {
    id: string;
    email: string;
    username: string;
    avatarUrl: string | null;
    createdAt: string;
    updatedAt: string;
};

export type AuthTokenResponseDto = {
    user: PublicUserDto;
    token: string;
};

export type UserResponseDto = {
    user: PublicUserDto;
}

export type MessageResponseDto = {
    message: string;
}