# What about the environment?

A plain-language note for city officials and judges, with the technical detail behind it.

**Short answer.** Signal timing changes how often cars stop and how long they wait, and both affect fuel and exhaust. In our simulation of one evening on Wolfe Road, the new timing cut stops per trip from 11.8 to 9.4, and the simulator's own fuel and CO₂ estimates came out about 3% lower. We do **not** claim that as a saving. It is one simulated evening, not a measurement on a real street, and it is not compared with Cupertino's real timing. What we can say is why the effect should point the right way, how big it was in the model, and how the city could measure it for real.

## 1. Why signal timing touches the environment

A car uses the most fuel, and makes the most exhaust, when it is **stopped with the engine running** and when it **accelerates again after a stop**. A traffic light sets how many cars stop and how long they sit. So timing that lets more cars flow through, with fewer stops and shorter queues, should mean less fuel burned and less exhaust at the same traffic level.

That is a general mechanism, not a result of ours. It also has a flip side: a light cannot give more green to one direction without taking it from another. Our plan gives Wolfe Road more green. The start points that wait longest on Wolfe waited longer under the new plan (about 203 s more delay per trip, slide B7), so some cars idle longer even while the average improves. An honest environmental picture includes who waits, not only the average.

## 2. What our simulation measured

One simulated evening on Wolfe Road, 4:30 PM to 6:30 PM, the same traffic under both timings. The evening is one of the 20 held-out test evenings (seed 200). CO₂ and fuel come from the traffic simulator's built-in emission model (SUMO), added up over every simulated trip that started in the window.

| Wolfe Road, one simulated evening | Current timing | Our timing |
|---|---:|---:|
| Stops per completed trip | 11.8 | 9.4 |
| Fuel | 3,516 L | 3,400 L |
| CO₂ | 8,047 kg | 7,782 kg |

Fuel and CO₂ are each about 3% lower. They move together in this model. Source: `dashboard/console/data/wolfe/metrics.json`, shown on the console's road details screen.

**De Anza Boulevard.** The tool kept the old timing, so the simulation shows no change in stops, fuel or CO₂ there. Declining to change a road is also a result.

## 3. What this does not tell us

- **It is a model, not a meter.** The CO₂ and fuel numbers are estimates from a simulator, not readings from real cars or air monitors.
- **One evening.** We computed fuel and CO₂ for this one simulated evening only. We did not turn it into a yearly figure, and we should not: evenings differ.
- **Not Cupertino's real timing.** The "current timing" is a modeled stale plan, not the city's verified timing. See [PROJECT-DETAILS.md](PROJECT-DETAILS.md).
- **Simulated traffic.** The test roads use made-up traffic, hidden from the learner. A real vehicle mix (more electric cars, trucks, buses) would change the numbers.
- **Not everything is modeled.** We did not model air quality near homes and schools, noise, pedestrians, cyclists or transit. A timing change could affect each of them.
- **Team rule.** Our own rules say we must not claim emissions savings (see [PROJECT-DETAILS.md](PROJECT-DETAILS.md#rules-for-what-we-say)). This note reports what the simulation measured and stops there.

## 4. The wider picture (context, not our results)

- **Why this is worth testing.** Trips that stop less burn less. That is why cities and companies work on signal timing as a low-cost way to cut waste, because it changes settings on lights that already exist instead of building new road.
- **A reference point from outside our project.** Google reports early numbers for its Project Green Light, which also sends timing recommendations to city engineers: "up to 30% reduction in stops and up to 10% reduction in emissions" as a *potential*. Its footnotes say the stop figure comes from early data and the emissions figure from a Department of Energy model with a single-vehicle-type approximation. These are Google's numbers, not ours, and are a different system on different roads. Source: [research-hardware.md](research-hardware.md), item 4.
- **Where the benefit would likely show up.** At the intersections themselves (fewer cars idling at red lights and in queues), and along corridors where a coordinated plan lets cars pass several lights in a row. Whether neighbors see a difference in air or noise is not something we measured.
- **What stays the same.** Our tool never controls a real light. An engineer reviews each recommendation and decides. The console also previews a monitor that would tell the engineer to go back if traffic looks clearly worse. That monitor is a prototype: in simulation it passed on Wolfe but raised false alarms on De Anza, so it is not dependable yet.

## 5. How a real pilot would measure the environmental effect

1. **Pick one corridor** and a few weeks of normal traffic. Record the city's own signal logs and detector counts *before* any change.
2. **Apply the engineer-approved plan** on that corridor only, in the same time-of-day window, and keep recording.
3. **Compare like with like:** same weekdays and hours, adjusting for traffic volume, weather, school calendar and incidents.
4. **Estimate fuel and emissions** from the measured stops, delays and vehicle counts using an accepted emissions model (EPA's MOVES is the standard one in the US), with the real mix of vehicles.
5. **Look at side streets and ramps,** not only the main road, and report the worst-off movement as well as the average, so a gain on one road is not a loss on another.
6. **Keep a way back:** if delay or stops get worse, restore the old timing. Do not rely on our prototype monitor for this; use the city's own checks.

## 6. Questions a council member might ask

**How much CO₂ will this save in a year?**
We can't say yet. In the simulation, one evening on Wolfe Road came out about 3% lower. We have not scaled that up, and a real pilot would give a number the city can trust.

**Will the air be cleaner near homes and schools?**
Fewer stops and shorter queues should help in principle. We did not measure air quality or noise, so we make no claim.

**Could it make things worse somewhere?**
On Wolfe, the average improved, but the worst-off start point waited longer, so some drivers idle more. That is why the engineer reviews the plan and why a pilot should watch side streets.

**Why did the tool say no on De Anza?**
The best new timing jammed the road in 4 of 10 practice runs. A later check found it would have been 6.4% worse. Keeping the old timing avoids a plan that could add idling there.

**Does this need new equipment or new road?**
The idea is a recommendation for an engineer to apply to existing lights. We have not costed a real deployment or checked a city's equipment, so we make no claim about cost.

**What would you want from the city to test this?**
The real signal timing for a corridor, detector counts, and permission to run a monitored trial with the old plan as the fallback.
