import json,math
P=(-1214,247)
y=math.degrees(math.atan2(-950-P[0],170-P[1]))
line=[[-985,84],[-966,134],[-937,210],[-925,243]]
bridge=[[916,-1030],[876,-1003],[800,-948],[700,-877],[600,-806],[500,-735],[434,-688]]
hero={"mode":"follow","yaw":y,"back":11.5,"up":1.25,"pitch":13,"fov":62,"side":0,"to":{"back":9.5}}
takes=[{"name":"hero","line":line,"speed":0,"start":110,"len":3.0,"cam":hero,"man":[1.7,-1.5,155]},
{"name":"manA","line":line,"speed":0,"start":110,"len":0.4,"cam":dict(hero,to={}),"man":[1.7,-1.5,155]},
{"name":"bridge","line":bridge,"speed":13,"start":300,"len":2.8,"cam":{"mode":"chase","back":6.8,"up":1.0,"yaw":8,"pitch":3,"fov":55,"to":{"back":5.6,"up":0.8}}}]
json.dump(takes,open("cut.json","w"))
