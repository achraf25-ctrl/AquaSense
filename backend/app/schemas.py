from datetime import datetime
from typing import Annotated, Literal
from pydantic import BaseModel, ConfigDict, Field, model_validator

Percent = Annotated[int, Field(ge=0, le=100, strict=True)]
Text = Annotated[str, Field(min_length=1, max_length=2000)]


class Data(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid", allow_inf_nan=False)


class Reading(Data):
    temperature: float
    air_humidity: Percent
    soil_humidity: Percent
    timestamp: datetime | None = None


class Event(Data):
    description: Annotated[str, Field(min_length=1, max_length=240)]
    timestamp: datetime


class Context(Data):
    temperature: float | None = None
    air_humidity: Percent | None = None
    soil_humidity: Percent | None = None
    soil_threshold: Percent
    pump_on: bool
    is_soil_dry: bool = False
    measurement_id: Literal["M1", "M2", "M3", "M4"] | None = None
    data_source: Literal["simulation"]
    recent_readings: list[Reading] = Field(default_factory=list, max_length=5)
    recent_events: list[Event] = Field(default_factory=list, max_length=10)

    @model_validator(mode="after")
    def check(self):
        sensors = (self.temperature, self.air_humidity, self.soil_humidity, self.measurement_id)
        if sum(x is None for x in sensors) not in (0, 4):
            raise ValueError("Mesure incomplète")
        self.is_soil_dry = self.soil_humidity is not None and self.soil_humidity < self.soil_threshold
        return self


class Turn(Data):
    role: Literal["user", "assistant"]
    content: Annotated[str, Field(min_length=1, max_length=5000)]


class RequestBody(Data):
    message: Text
    context: Context
    history: list[Turn] = Field(default_factory=list, max_length=8)
