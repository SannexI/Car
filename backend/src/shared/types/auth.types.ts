import {Request} from 'express';

export type AuthUser = {
    id: string;
    email: string;
  };
  
  export type AuthJwtPayload = {
    userId: string;
    email: string;
  };
  
  export type RequestWithAuthUser = Request & {
    user?: AuthUser;
  };