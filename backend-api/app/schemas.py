from pydantic import BaseModel, EmailStr, Field
from typing import Optional, List
from datetime import datetime

# User Schemas
class UserBase(BaseModel):
    email: EmailStr
    username: str
    full_name: Optional[str] = None

class UserCreate(UserBase):
    password: str

class UserUpdate(BaseModel):
    email: Optional[EmailStr] = None
    full_name: Optional[str] = None
    password: Optional[str] = None

class User(UserBase):
    id: int
    is_active: bool
    is_admin: bool
    created_at: datetime

    class Config:
        from_attributes = True

# Token Schemas
class Token(BaseModel):
    access_token: str
    token_type: str

class TokenData(BaseModel):
    username: Optional[str] = None

# Report Schemas
class ReportImageBase(BaseModel):
    filename: str
    description: Optional[str] = None

class ReportImageCreate(ReportImageBase):
    pass

class ReportImage(ReportImageBase):
    id: int
    report_id: int
    file_path: str
    file_size: Optional[int] = None
    created_at: datetime

    class Config:
        from_attributes = True

class ReportAudioBase(BaseModel):
    filename: str

class ReportAudioCreate(ReportAudioBase):
    duration: Optional[int] = None

class ReportAudio(ReportAudioBase):
    id: int
    report_id: int
    file_path: str
    file_size: Optional[int] = None
    duration: Optional[int] = None
    created_at: datetime

    class Config:
        from_attributes = True

class ReportBase(BaseModel):
    title: str
    description: Optional[str] = None
    latitude: Optional[str] = None
    longitude: Optional[str] = None
    location_name: Optional[str] = None

class ReportCreate(ReportBase):
    client_id: Optional[str] = None

class ReportUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    latitude: Optional[str] = None
    longitude: Optional[str] = None
    location_name: Optional[str] = None
    status: Optional[str] = None

class Report(ReportBase):
    id: int
    user_id: int
    status: str
    created_at: datetime
    updated_at: datetime
    synced_at: Optional[datetime] = None
    client_id: Optional[str] = None
    images: List[ReportImage] = []
    audios: List[ReportAudio] = []

    class Config:
        from_attributes = True

# Sync Schemas
class SyncRequest(BaseModel):
    last_sync: Optional[datetime] = None
    reports: List[ReportCreate] = []

class SyncResponse(BaseModel):
    success: bool
    synced_reports: List[Report]
    server_reports: List[Report]
    message: str
