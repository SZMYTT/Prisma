import enum
import uuid
from datetime import datetime
from sqlalchemy import Column, String, Integer, Boolean, Text, Enum as SAEnum, TIMESTAMP, ForeignKey, ARRAY
from sqlalchemy.dialects.postgresql import UUID, JSONB
from sqlalchemy.orm import declarative_base

Base = declarative_base()

class TaskStatus(str, enum.Enum):
    PENDING   = "PENDING"
    LOCKED    = "LOCKED"
    RUNNING   = "RUNNING"
    FAILED    = "FAILED"
    COMPLETED = "COMPLETED"
    BLOCKED   = "BLOCKED"

class NodeStatus(str, enum.Enum):
    IDLE      = "IDLE"
    BUSY      = "BUSY"
    OFFLINE   = "OFFLINE"
    PREEMPTED = "PREEMPTED"

class GridProject(Base):
    __tablename__ = "projects"
    __table_args__ = {"schema": "grid"}
    id         = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name       = Column(String(100), nullable=False, unique=True)
    category   = Column(String(50), nullable=False)
    is_paused  = Column(Boolean, default=False)
    created_at = Column(TIMESTAMP(timezone=True), default=datetime.utcnow)

class GridNode(Base):
    __tablename__ = "nodes"
    __table_args__ = {"schema": "grid"}
    id             = Column(String(100), primary_key=True)
    ollama_url     = Column(Text, nullable=False, default="http://localhost:11434")
    capabilities   = Column(JSONB, nullable=False, default=list)
    current_status = Column(SAEnum(NodeStatus, schema="grid"), default=NodeStatus.IDLE)
    last_ping      = Column(TIMESTAMP(timezone=True), default=datetime.utcnow)

class GridTask(Base):
    __tablename__ = "grid_tasks"
    __table_args__ = {"schema": "grid"}
    id           = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    project_id   = Column(UUID(as_uuid=True), ForeignKey("grid.projects.id", ondelete="CASCADE"), nullable=False)
    status       = Column(SAEnum(TaskStatus, schema="grid"), default=TaskStatus.PENDING)
    priority     = Column(Integer, default=50)
    dependencies = Column(ARRAY(UUID(as_uuid=True)), default=list)
    hardware_req = Column(String(50), nullable=False)
    target_model = Column(String(100))
    payload      = Column(JSONB, nullable=False)
    # payload_hash is GENERATED ALWAYS AS (md5(payload::text)) STORED
    # We do NOT declare payload_hash as writable here.
    results      = Column(JSONB)
    error_log    = Column(Text)
    node_id      = Column(String(100), ForeignKey("grid.nodes.id", ondelete="SET NULL"))
    created_at   = Column(TIMESTAMP(timezone=True), default=datetime.utcnow)
    updated_at   = Column(TIMESTAMP(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)
