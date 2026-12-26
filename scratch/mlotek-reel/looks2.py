"""Second round (F: the first was too gloomy): lighter, more colour, less grain."""
from looks import *
import numpy as np
LOOKS=[
 ('1 Night drive, lighter',lambda a:drive(a,exp=1.25,sat=.85,vig=.2,grain=.012,rod=.45,curve=((0,.015),(.15,.12),(.4,.4),(.7,.74),(1,.97)))),
 ('2 Clear night',lambda a:tone(a,exp=1.0,sat=.92,keep=1,sh=(.86,.97,1.14),hi=(1.03,1,.96),vig=.22,grain=.01,mist=.15,hal=.3,white=.98)),
 ('3 Warm windows, blue city',lambda a:tone(a,exp=1.05,sat=.75,keep=1,sh=(.66,.94,1.4),hi=(1.06,1,.92),vig=.22,grain=.01,mist=.18,hal=.35,white=.98)),
 ('4 Golden',lambda a:tone(a,exp=1.05,sat=.95,keep=1,sh=(1.06,1,.9),hi=(1.1,1,.82),vig=.22,grain=.01,mist=.2,hal=.45,white=.98)),
 ('5 Quiet autumn',lambda a:tone(a,exp=1.05,sat=.68,keep=.9,sh=(1.0,.99,1.02),hi=(1.05,1,.93),vig=.2,grain=.014,mist=.2,hal=.3,lift=.02,white=.96)),
 ('6 Soft film',lambda a:tone(a,exp=1.1,sat=.72,keep=.6,lift=.045,white=.92,sh=(.96,1,1.08),hi=(1.06,1,.9),vig=.22,grain=.018,mist=.35)),
]
