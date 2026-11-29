* Compilacion a codigo TM
* File: Ejercicio 5 - Venta de boletos en un estadio.tm
* Standard prelude:
  0:     LD  6,0(0) 	load maxaddress from location 0
  1:     ST  0,0(0) 	clear location 0
* End of standard prelude.
* declaracion float: p1 -> 0(5)
* declaracion float: p2 -> 1(5)
* declaracion float: p3 -> 2(5)
* declaracion float: p4 -> 3(5)
* declaracion float: p5 -> 4(5)
* declaracion float: precio -> 5(5)
* declaracion float: importe -> 6(5)
* declaracion float: recaudacion -> 7(5)
* declaracion int: clave -> 8(5)
* declaracion int: cant -> 9(5)
* declaracion int: b1 -> 10(5)
* declaracion int: b2 -> 11(5)
* declaracion int: b3 -> 12(5)
* declaracion int: b4 -> 13(5)
* declaracion int: b5 -> 14(5)
* -> write string "=== Ejercicio 5: Venta de boletos en un estadio ===\n"
  2:    LDC  0,61(0) 	load char "="
  3:   OUTC  0,0,0 	write char
  4:    LDC  0,61(0) 	load char "="
  5:   OUTC  0,0,0 	write char
  6:    LDC  0,61(0) 	load char "="
  7:   OUTC  0,0,0 	write char
  8:    LDC  0,32(0) 	load char " "
  9:   OUTC  0,0,0 	write char
 10:    LDC  0,69(0) 	load char "E"
 11:   OUTC  0,0,0 	write char
 12:    LDC  0,106(0) 	load char "j"
 13:   OUTC  0,0,0 	write char
 14:    LDC  0,101(0) 	load char "e"
 15:   OUTC  0,0,0 	write char
 16:    LDC  0,114(0) 	load char "r"
 17:   OUTC  0,0,0 	write char
 18:    LDC  0,99(0) 	load char "c"
 19:   OUTC  0,0,0 	write char
 20:    LDC  0,105(0) 	load char "i"
 21:   OUTC  0,0,0 	write char
 22:    LDC  0,99(0) 	load char "c"
 23:   OUTC  0,0,0 	write char
 24:    LDC  0,105(0) 	load char "i"
 25:   OUTC  0,0,0 	write char
 26:    LDC  0,111(0) 	load char "o"
 27:   OUTC  0,0,0 	write char
 28:    LDC  0,32(0) 	load char " "
 29:   OUTC  0,0,0 	write char
 30:    LDC  0,53(0) 	load char "5"
 31:   OUTC  0,0,0 	write char
 32:    LDC  0,58(0) 	load char ":"
 33:   OUTC  0,0,0 	write char
 34:    LDC  0,32(0) 	load char " "
 35:   OUTC  0,0,0 	write char
 36:    LDC  0,86(0) 	load char "V"
 37:   OUTC  0,0,0 	write char
 38:    LDC  0,101(0) 	load char "e"
 39:   OUTC  0,0,0 	write char
 40:    LDC  0,110(0) 	load char "n"
 41:   OUTC  0,0,0 	write char
 42:    LDC  0,116(0) 	load char "t"
 43:   OUTC  0,0,0 	write char
 44:    LDC  0,97(0) 	load char "a"
 45:   OUTC  0,0,0 	write char
 46:    LDC  0,32(0) 	load char " "
 47:   OUTC  0,0,0 	write char
 48:    LDC  0,100(0) 	load char "d"
 49:   OUTC  0,0,0 	write char
 50:    LDC  0,101(0) 	load char "e"
 51:   OUTC  0,0,0 	write char
 52:    LDC  0,32(0) 	load char " "
 53:   OUTC  0,0,0 	write char
 54:    LDC  0,98(0) 	load char "b"
 55:   OUTC  0,0,0 	write char
 56:    LDC  0,111(0) 	load char "o"
 57:   OUTC  0,0,0 	write char
 58:    LDC  0,108(0) 	load char "l"
 59:   OUTC  0,0,0 	write char
 60:    LDC  0,101(0) 	load char "e"
 61:   OUTC  0,0,0 	write char
 62:    LDC  0,116(0) 	load char "t"
 63:   OUTC  0,0,0 	write char
 64:    LDC  0,111(0) 	load char "o"
 65:   OUTC  0,0,0 	write char
 66:    LDC  0,115(0) 	load char "s"
 67:   OUTC  0,0,0 	write char
 68:    LDC  0,32(0) 	load char " "
 69:   OUTC  0,0,0 	write char
 70:    LDC  0,101(0) 	load char "e"
 71:   OUTC  0,0,0 	write char
 72:    LDC  0,110(0) 	load char "n"
 73:   OUTC  0,0,0 	write char
 74:    LDC  0,32(0) 	load char " "
 75:   OUTC  0,0,0 	write char
 76:    LDC  0,117(0) 	load char "u"
 77:   OUTC  0,0,0 	write char
 78:    LDC  0,110(0) 	load char "n"
 79:   OUTC  0,0,0 	write char
 80:    LDC  0,32(0) 	load char " "
 81:   OUTC  0,0,0 	write char
 82:    LDC  0,101(0) 	load char "e"
 83:   OUTC  0,0,0 	write char
 84:    LDC  0,115(0) 	load char "s"
 85:   OUTC  0,0,0 	write char
 86:    LDC  0,116(0) 	load char "t"
 87:   OUTC  0,0,0 	write char
 88:    LDC  0,97(0) 	load char "a"
 89:   OUTC  0,0,0 	write char
 90:    LDC  0,100(0) 	load char "d"
 91:   OUTC  0,0,0 	write char
 92:    LDC  0,105(0) 	load char "i"
 93:   OUTC  0,0,0 	write char
 94:    LDC  0,111(0) 	load char "o"
 95:   OUTC  0,0,0 	write char
 96:    LDC  0,32(0) 	load char " "
 97:   OUTC  0,0,0 	write char
 98:    LDC  0,61(0) 	load char "="
 99:   OUTC  0,0,0 	write char
100:    LDC  0,61(0) 	load char "="
101:   OUTC  0,0,0 	write char
102:    LDC  0,61(0) 	load char "="
103:   OUTC  0,0,0 	write char
104:    LDC  0,10(0) 	load char "\n"
105:   OUTC  0,0,0 	write char
* <- write string
* -> write string "Precio de la localidad 1: "
106:    LDC  0,80(0) 	load char "P"
107:   OUTC  0,0,0 	write char
108:    LDC  0,114(0) 	load char "r"
109:   OUTC  0,0,0 	write char
110:    LDC  0,101(0) 	load char "e"
111:   OUTC  0,0,0 	write char
112:    LDC  0,99(0) 	load char "c"
113:   OUTC  0,0,0 	write char
114:    LDC  0,105(0) 	load char "i"
115:   OUTC  0,0,0 	write char
116:    LDC  0,111(0) 	load char "o"
117:   OUTC  0,0,0 	write char
118:    LDC  0,32(0) 	load char " "
119:   OUTC  0,0,0 	write char
120:    LDC  0,100(0) 	load char "d"
121:   OUTC  0,0,0 	write char
122:    LDC  0,101(0) 	load char "e"
123:   OUTC  0,0,0 	write char
124:    LDC  0,32(0) 	load char " "
125:   OUTC  0,0,0 	write char
126:    LDC  0,108(0) 	load char "l"
127:   OUTC  0,0,0 	write char
128:    LDC  0,97(0) 	load char "a"
129:   OUTC  0,0,0 	write char
130:    LDC  0,32(0) 	load char " "
131:   OUTC  0,0,0 	write char
132:    LDC  0,108(0) 	load char "l"
133:   OUTC  0,0,0 	write char
134:    LDC  0,111(0) 	load char "o"
135:   OUTC  0,0,0 	write char
136:    LDC  0,99(0) 	load char "c"
137:   OUTC  0,0,0 	write char
138:    LDC  0,97(0) 	load char "a"
139:   OUTC  0,0,0 	write char
140:    LDC  0,108(0) 	load char "l"
141:   OUTC  0,0,0 	write char
142:    LDC  0,105(0) 	load char "i"
143:   OUTC  0,0,0 	write char
144:    LDC  0,100(0) 	load char "d"
145:   OUTC  0,0,0 	write char
146:    LDC  0,97(0) 	load char "a"
147:   OUTC  0,0,0 	write char
148:    LDC  0,100(0) 	load char "d"
149:   OUTC  0,0,0 	write char
150:    LDC  0,32(0) 	load char " "
151:   OUTC  0,0,0 	write char
152:    LDC  0,49(0) 	load char "1"
153:   OUTC  0,0,0 	write char
154:    LDC  0,58(0) 	load char ":"
155:   OUTC  0,0,0 	write char
156:    LDC  0,32(0) 	load char " "
157:   OUTC  0,0,0 	write char
* <- write string
158:     IN  0,0,0 	read real value
159:    LDC  1,0.0(0) 	read: load 0.0
160:    ADD  0,0,1 	read: ac = ac + 0.0
161:     ST  0,0(5) 	read: store value
* -> write string "Precio de la localidad 2: "
162:    LDC  0,80(0) 	load char "P"
163:   OUTC  0,0,0 	write char
164:    LDC  0,114(0) 	load char "r"
165:   OUTC  0,0,0 	write char
166:    LDC  0,101(0) 	load char "e"
167:   OUTC  0,0,0 	write char
168:    LDC  0,99(0) 	load char "c"
169:   OUTC  0,0,0 	write char
170:    LDC  0,105(0) 	load char "i"
171:   OUTC  0,0,0 	write char
172:    LDC  0,111(0) 	load char "o"
173:   OUTC  0,0,0 	write char
174:    LDC  0,32(0) 	load char " "
175:   OUTC  0,0,0 	write char
176:    LDC  0,100(0) 	load char "d"
177:   OUTC  0,0,0 	write char
178:    LDC  0,101(0) 	load char "e"
179:   OUTC  0,0,0 	write char
180:    LDC  0,32(0) 	load char " "
181:   OUTC  0,0,0 	write char
182:    LDC  0,108(0) 	load char "l"
183:   OUTC  0,0,0 	write char
184:    LDC  0,97(0) 	load char "a"
185:   OUTC  0,0,0 	write char
186:    LDC  0,32(0) 	load char " "
187:   OUTC  0,0,0 	write char
188:    LDC  0,108(0) 	load char "l"
189:   OUTC  0,0,0 	write char
190:    LDC  0,111(0) 	load char "o"
191:   OUTC  0,0,0 	write char
192:    LDC  0,99(0) 	load char "c"
193:   OUTC  0,0,0 	write char
194:    LDC  0,97(0) 	load char "a"
195:   OUTC  0,0,0 	write char
196:    LDC  0,108(0) 	load char "l"
197:   OUTC  0,0,0 	write char
198:    LDC  0,105(0) 	load char "i"
199:   OUTC  0,0,0 	write char
200:    LDC  0,100(0) 	load char "d"
201:   OUTC  0,0,0 	write char
202:    LDC  0,97(0) 	load char "a"
203:   OUTC  0,0,0 	write char
204:    LDC  0,100(0) 	load char "d"
205:   OUTC  0,0,0 	write char
206:    LDC  0,32(0) 	load char " "
207:   OUTC  0,0,0 	write char
208:    LDC  0,50(0) 	load char "2"
209:   OUTC  0,0,0 	write char
210:    LDC  0,58(0) 	load char ":"
211:   OUTC  0,0,0 	write char
212:    LDC  0,32(0) 	load char " "
213:   OUTC  0,0,0 	write char
* <- write string
214:     IN  0,0,0 	read real value
215:    LDC  1,0.0(0) 	read: load 0.0
216:    ADD  0,0,1 	read: ac = ac + 0.0
217:     ST  0,1(5) 	read: store value
* -> write string "Precio de la localidad 3: "
218:    LDC  0,80(0) 	load char "P"
219:   OUTC  0,0,0 	write char
220:    LDC  0,114(0) 	load char "r"
221:   OUTC  0,0,0 	write char
222:    LDC  0,101(0) 	load char "e"
223:   OUTC  0,0,0 	write char
224:    LDC  0,99(0) 	load char "c"
225:   OUTC  0,0,0 	write char
226:    LDC  0,105(0) 	load char "i"
227:   OUTC  0,0,0 	write char
228:    LDC  0,111(0) 	load char "o"
229:   OUTC  0,0,0 	write char
230:    LDC  0,32(0) 	load char " "
231:   OUTC  0,0,0 	write char
232:    LDC  0,100(0) 	load char "d"
233:   OUTC  0,0,0 	write char
234:    LDC  0,101(0) 	load char "e"
235:   OUTC  0,0,0 	write char
236:    LDC  0,32(0) 	load char " "
237:   OUTC  0,0,0 	write char
238:    LDC  0,108(0) 	load char "l"
239:   OUTC  0,0,0 	write char
240:    LDC  0,97(0) 	load char "a"
241:   OUTC  0,0,0 	write char
242:    LDC  0,32(0) 	load char " "
243:   OUTC  0,0,0 	write char
244:    LDC  0,108(0) 	load char "l"
245:   OUTC  0,0,0 	write char
246:    LDC  0,111(0) 	load char "o"
247:   OUTC  0,0,0 	write char
248:    LDC  0,99(0) 	load char "c"
249:   OUTC  0,0,0 	write char
250:    LDC  0,97(0) 	load char "a"
251:   OUTC  0,0,0 	write char
252:    LDC  0,108(0) 	load char "l"
253:   OUTC  0,0,0 	write char
254:    LDC  0,105(0) 	load char "i"
255:   OUTC  0,0,0 	write char
256:    LDC  0,100(0) 	load char "d"
257:   OUTC  0,0,0 	write char
258:    LDC  0,97(0) 	load char "a"
259:   OUTC  0,0,0 	write char
260:    LDC  0,100(0) 	load char "d"
261:   OUTC  0,0,0 	write char
262:    LDC  0,32(0) 	load char " "
263:   OUTC  0,0,0 	write char
264:    LDC  0,51(0) 	load char "3"
265:   OUTC  0,0,0 	write char
266:    LDC  0,58(0) 	load char ":"
267:   OUTC  0,0,0 	write char
268:    LDC  0,32(0) 	load char " "
269:   OUTC  0,0,0 	write char
* <- write string
270:     IN  0,0,0 	read real value
271:    LDC  1,0.0(0) 	read: load 0.0
272:    ADD  0,0,1 	read: ac = ac + 0.0
273:     ST  0,2(5) 	read: store value
* -> write string "Precio de la localidad 4: "
274:    LDC  0,80(0) 	load char "P"
275:   OUTC  0,0,0 	write char
276:    LDC  0,114(0) 	load char "r"
277:   OUTC  0,0,0 	write char
278:    LDC  0,101(0) 	load char "e"
279:   OUTC  0,0,0 	write char
280:    LDC  0,99(0) 	load char "c"
281:   OUTC  0,0,0 	write char
282:    LDC  0,105(0) 	load char "i"
283:   OUTC  0,0,0 	write char
284:    LDC  0,111(0) 	load char "o"
285:   OUTC  0,0,0 	write char
286:    LDC  0,32(0) 	load char " "
287:   OUTC  0,0,0 	write char
288:    LDC  0,100(0) 	load char "d"
289:   OUTC  0,0,0 	write char
290:    LDC  0,101(0) 	load char "e"
291:   OUTC  0,0,0 	write char
292:    LDC  0,32(0) 	load char " "
293:   OUTC  0,0,0 	write char
294:    LDC  0,108(0) 	load char "l"
295:   OUTC  0,0,0 	write char
296:    LDC  0,97(0) 	load char "a"
297:   OUTC  0,0,0 	write char
298:    LDC  0,32(0) 	load char " "
299:   OUTC  0,0,0 	write char
300:    LDC  0,108(0) 	load char "l"
301:   OUTC  0,0,0 	write char
302:    LDC  0,111(0) 	load char "o"
303:   OUTC  0,0,0 	write char
304:    LDC  0,99(0) 	load char "c"
305:   OUTC  0,0,0 	write char
306:    LDC  0,97(0) 	load char "a"
307:   OUTC  0,0,0 	write char
308:    LDC  0,108(0) 	load char "l"
309:   OUTC  0,0,0 	write char
310:    LDC  0,105(0) 	load char "i"
311:   OUTC  0,0,0 	write char
312:    LDC  0,100(0) 	load char "d"
313:   OUTC  0,0,0 	write char
314:    LDC  0,97(0) 	load char "a"
315:   OUTC  0,0,0 	write char
316:    LDC  0,100(0) 	load char "d"
317:   OUTC  0,0,0 	write char
318:    LDC  0,32(0) 	load char " "
319:   OUTC  0,0,0 	write char
320:    LDC  0,52(0) 	load char "4"
321:   OUTC  0,0,0 	write char
322:    LDC  0,58(0) 	load char ":"
323:   OUTC  0,0,0 	write char
324:    LDC  0,32(0) 	load char " "
325:   OUTC  0,0,0 	write char
* <- write string
326:     IN  0,0,0 	read real value
327:    LDC  1,0.0(0) 	read: load 0.0
328:    ADD  0,0,1 	read: ac = ac + 0.0
329:     ST  0,3(5) 	read: store value
* -> write string "Precio de la localidad 5: "
330:    LDC  0,80(0) 	load char "P"
331:   OUTC  0,0,0 	write char
332:    LDC  0,114(0) 	load char "r"
333:   OUTC  0,0,0 	write char
334:    LDC  0,101(0) 	load char "e"
335:   OUTC  0,0,0 	write char
336:    LDC  0,99(0) 	load char "c"
337:   OUTC  0,0,0 	write char
338:    LDC  0,105(0) 	load char "i"
339:   OUTC  0,0,0 	write char
340:    LDC  0,111(0) 	load char "o"
341:   OUTC  0,0,0 	write char
342:    LDC  0,32(0) 	load char " "
343:   OUTC  0,0,0 	write char
344:    LDC  0,100(0) 	load char "d"
345:   OUTC  0,0,0 	write char
346:    LDC  0,101(0) 	load char "e"
347:   OUTC  0,0,0 	write char
348:    LDC  0,32(0) 	load char " "
349:   OUTC  0,0,0 	write char
350:    LDC  0,108(0) 	load char "l"
351:   OUTC  0,0,0 	write char
352:    LDC  0,97(0) 	load char "a"
353:   OUTC  0,0,0 	write char
354:    LDC  0,32(0) 	load char " "
355:   OUTC  0,0,0 	write char
356:    LDC  0,108(0) 	load char "l"
357:   OUTC  0,0,0 	write char
358:    LDC  0,111(0) 	load char "o"
359:   OUTC  0,0,0 	write char
360:    LDC  0,99(0) 	load char "c"
361:   OUTC  0,0,0 	write char
362:    LDC  0,97(0) 	load char "a"
363:   OUTC  0,0,0 	write char
364:    LDC  0,108(0) 	load char "l"
365:   OUTC  0,0,0 	write char
366:    LDC  0,105(0) 	load char "i"
367:   OUTC  0,0,0 	write char
368:    LDC  0,100(0) 	load char "d"
369:   OUTC  0,0,0 	write char
370:    LDC  0,97(0) 	load char "a"
371:   OUTC  0,0,0 	write char
372:    LDC  0,100(0) 	load char "d"
373:   OUTC  0,0,0 	write char
374:    LDC  0,32(0) 	load char " "
375:   OUTC  0,0,0 	write char
376:    LDC  0,53(0) 	load char "5"
377:   OUTC  0,0,0 	write char
378:    LDC  0,58(0) 	load char ":"
379:   OUTC  0,0,0 	write char
380:    LDC  0,32(0) 	load char " "
381:   OUTC  0,0,0 	write char
* <- write string
382:     IN  0,0,0 	read real value
383:    LDC  1,0.0(0) 	read: load 0.0
384:    ADD  0,0,1 	read: ac = ac + 0.0
385:     ST  0,4(5) 	read: store value
* -> assign
* -> Const
386:    LDC  0,0(0) 	load const
* <- Const
387:     ST  0,10(5) 	assign: store value
* <- assign
* -> assign
* -> Const
388:    LDC  0,0(0) 	load const
* <- Const
389:     ST  0,11(5) 	assign: store value
* <- assign
* -> assign
* -> Const
390:    LDC  0,0(0) 	load const
* <- Const
391:     ST  0,12(5) 	assign: store value
* <- assign
* -> assign
* -> Const
392:    LDC  0,0(0) 	load const
* <- Const
393:     ST  0,13(5) 	assign: store value
* <- assign
* -> assign
* -> Const
394:    LDC  0,0(0) 	load const
* <- Const
395:     ST  0,14(5) 	assign: store value
* <- assign
* -> assign
* -> Const
396:    LDC  0,0.0(0) 	load const
* <- Const
397:     ST  0,7(5) 	assign: store value
* <- assign
* -> write string "Capture cada venta (clave y cantidad). Termine con -1 y -1.\n"
398:    LDC  0,67(0) 	load char "C"
399:   OUTC  0,0,0 	write char
400:    LDC  0,97(0) 	load char "a"
401:   OUTC  0,0,0 	write char
402:    LDC  0,112(0) 	load char "p"
403:   OUTC  0,0,0 	write char
404:    LDC  0,116(0) 	load char "t"
405:   OUTC  0,0,0 	write char
406:    LDC  0,117(0) 	load char "u"
407:   OUTC  0,0,0 	write char
408:    LDC  0,114(0) 	load char "r"
409:   OUTC  0,0,0 	write char
410:    LDC  0,101(0) 	load char "e"
411:   OUTC  0,0,0 	write char
412:    LDC  0,32(0) 	load char " "
413:   OUTC  0,0,0 	write char
414:    LDC  0,99(0) 	load char "c"
415:   OUTC  0,0,0 	write char
416:    LDC  0,97(0) 	load char "a"
417:   OUTC  0,0,0 	write char
418:    LDC  0,100(0) 	load char "d"
419:   OUTC  0,0,0 	write char
420:    LDC  0,97(0) 	load char "a"
421:   OUTC  0,0,0 	write char
422:    LDC  0,32(0) 	load char " "
423:   OUTC  0,0,0 	write char
424:    LDC  0,118(0) 	load char "v"
425:   OUTC  0,0,0 	write char
426:    LDC  0,101(0) 	load char "e"
427:   OUTC  0,0,0 	write char
428:    LDC  0,110(0) 	load char "n"
429:   OUTC  0,0,0 	write char
430:    LDC  0,116(0) 	load char "t"
431:   OUTC  0,0,0 	write char
432:    LDC  0,97(0) 	load char "a"
433:   OUTC  0,0,0 	write char
434:    LDC  0,32(0) 	load char " "
435:   OUTC  0,0,0 	write char
436:    LDC  0,40(0) 	load char "("
437:   OUTC  0,0,0 	write char
438:    LDC  0,99(0) 	load char "c"
439:   OUTC  0,0,0 	write char
440:    LDC  0,108(0) 	load char "l"
441:   OUTC  0,0,0 	write char
442:    LDC  0,97(0) 	load char "a"
443:   OUTC  0,0,0 	write char
444:    LDC  0,118(0) 	load char "v"
445:   OUTC  0,0,0 	write char
446:    LDC  0,101(0) 	load char "e"
447:   OUTC  0,0,0 	write char
448:    LDC  0,32(0) 	load char " "
449:   OUTC  0,0,0 	write char
450:    LDC  0,121(0) 	load char "y"
451:   OUTC  0,0,0 	write char
452:    LDC  0,32(0) 	load char " "
453:   OUTC  0,0,0 	write char
454:    LDC  0,99(0) 	load char "c"
455:   OUTC  0,0,0 	write char
456:    LDC  0,97(0) 	load char "a"
457:   OUTC  0,0,0 	write char
458:    LDC  0,110(0) 	load char "n"
459:   OUTC  0,0,0 	write char
460:    LDC  0,116(0) 	load char "t"
461:   OUTC  0,0,0 	write char
462:    LDC  0,105(0) 	load char "i"
463:   OUTC  0,0,0 	write char
464:    LDC  0,100(0) 	load char "d"
465:   OUTC  0,0,0 	write char
466:    LDC  0,97(0) 	load char "a"
467:   OUTC  0,0,0 	write char
468:    LDC  0,100(0) 	load char "d"
469:   OUTC  0,0,0 	write char
470:    LDC  0,41(0) 	load char ")"
471:   OUTC  0,0,0 	write char
472:    LDC  0,46(0) 	load char "."
473:   OUTC  0,0,0 	write char
474:    LDC  0,32(0) 	load char " "
475:   OUTC  0,0,0 	write char
476:    LDC  0,84(0) 	load char "T"
477:   OUTC  0,0,0 	write char
478:    LDC  0,101(0) 	load char "e"
479:   OUTC  0,0,0 	write char
480:    LDC  0,114(0) 	load char "r"
481:   OUTC  0,0,0 	write char
482:    LDC  0,109(0) 	load char "m"
483:   OUTC  0,0,0 	write char
484:    LDC  0,105(0) 	load char "i"
485:   OUTC  0,0,0 	write char
486:    LDC  0,110(0) 	load char "n"
487:   OUTC  0,0,0 	write char
488:    LDC  0,101(0) 	load char "e"
489:   OUTC  0,0,0 	write char
490:    LDC  0,32(0) 	load char " "
491:   OUTC  0,0,0 	write char
492:    LDC  0,99(0) 	load char "c"
493:   OUTC  0,0,0 	write char
494:    LDC  0,111(0) 	load char "o"
495:   OUTC  0,0,0 	write char
496:    LDC  0,110(0) 	load char "n"
497:   OUTC  0,0,0 	write char
498:    LDC  0,32(0) 	load char " "
499:   OUTC  0,0,0 	write char
500:    LDC  0,45(0) 	load char "-"
501:   OUTC  0,0,0 	write char
502:    LDC  0,49(0) 	load char "1"
503:   OUTC  0,0,0 	write char
504:    LDC  0,32(0) 	load char " "
505:   OUTC  0,0,0 	write char
506:    LDC  0,121(0) 	load char "y"
507:   OUTC  0,0,0 	write char
508:    LDC  0,32(0) 	load char " "
509:   OUTC  0,0,0 	write char
510:    LDC  0,45(0) 	load char "-"
511:   OUTC  0,0,0 	write char
512:    LDC  0,49(0) 	load char "1"
513:   OUTC  0,0,0 	write char
514:    LDC  0,46(0) 	load char "."
515:   OUTC  0,0,0 	write char
516:    LDC  0,10(0) 	load char "\n"
517:   OUTC  0,0,0 	write char
* <- write string
* -> write string "Clave de la venta: "
518:    LDC  0,67(0) 	load char "C"
519:   OUTC  0,0,0 	write char
520:    LDC  0,108(0) 	load char "l"
521:   OUTC  0,0,0 	write char
522:    LDC  0,97(0) 	load char "a"
523:   OUTC  0,0,0 	write char
524:    LDC  0,118(0) 	load char "v"
525:   OUTC  0,0,0 	write char
526:    LDC  0,101(0) 	load char "e"
527:   OUTC  0,0,0 	write char
528:    LDC  0,32(0) 	load char " "
529:   OUTC  0,0,0 	write char
530:    LDC  0,100(0) 	load char "d"
531:   OUTC  0,0,0 	write char
532:    LDC  0,101(0) 	load char "e"
533:   OUTC  0,0,0 	write char
534:    LDC  0,32(0) 	load char " "
535:   OUTC  0,0,0 	write char
536:    LDC  0,108(0) 	load char "l"
537:   OUTC  0,0,0 	write char
538:    LDC  0,97(0) 	load char "a"
539:   OUTC  0,0,0 	write char
540:    LDC  0,32(0) 	load char " "
541:   OUTC  0,0,0 	write char
542:    LDC  0,118(0) 	load char "v"
543:   OUTC  0,0,0 	write char
544:    LDC  0,101(0) 	load char "e"
545:   OUTC  0,0,0 	write char
546:    LDC  0,110(0) 	load char "n"
547:   OUTC  0,0,0 	write char
548:    LDC  0,116(0) 	load char "t"
549:   OUTC  0,0,0 	write char
550:    LDC  0,97(0) 	load char "a"
551:   OUTC  0,0,0 	write char
552:    LDC  0,58(0) 	load char ":"
553:   OUTC  0,0,0 	write char
554:    LDC  0,32(0) 	load char " "
555:   OUTC  0,0,0 	write char
* <- write string
556:     IN  0,0,0 	read integer value
557:     ST  0,8(5) 	read: store value
* -> write string "Cantidad de boletos: "
558:    LDC  0,67(0) 	load char "C"
559:   OUTC  0,0,0 	write char
560:    LDC  0,97(0) 	load char "a"
561:   OUTC  0,0,0 	write char
562:    LDC  0,110(0) 	load char "n"
563:   OUTC  0,0,0 	write char
564:    LDC  0,116(0) 	load char "t"
565:   OUTC  0,0,0 	write char
566:    LDC  0,105(0) 	load char "i"
567:   OUTC  0,0,0 	write char
568:    LDC  0,100(0) 	load char "d"
569:   OUTC  0,0,0 	write char
570:    LDC  0,97(0) 	load char "a"
571:   OUTC  0,0,0 	write char
572:    LDC  0,100(0) 	load char "d"
573:   OUTC  0,0,0 	write char
574:    LDC  0,32(0) 	load char " "
575:   OUTC  0,0,0 	write char
576:    LDC  0,100(0) 	load char "d"
577:   OUTC  0,0,0 	write char
578:    LDC  0,101(0) 	load char "e"
579:   OUTC  0,0,0 	write char
580:    LDC  0,32(0) 	load char " "
581:   OUTC  0,0,0 	write char
582:    LDC  0,98(0) 	load char "b"
583:   OUTC  0,0,0 	write char
584:    LDC  0,111(0) 	load char "o"
585:   OUTC  0,0,0 	write char
586:    LDC  0,108(0) 	load char "l"
587:   OUTC  0,0,0 	write char
588:    LDC  0,101(0) 	load char "e"
589:   OUTC  0,0,0 	write char
590:    LDC  0,116(0) 	load char "t"
591:   OUTC  0,0,0 	write char
592:    LDC  0,111(0) 	load char "o"
593:   OUTC  0,0,0 	write char
594:    LDC  0,115(0) 	load char "s"
595:   OUTC  0,0,0 	write char
596:    LDC  0,58(0) 	load char ":"
597:   OUTC  0,0,0 	write char
598:    LDC  0,32(0) 	load char " "
599:   OUTC  0,0,0 	write char
* <- write string
600:     IN  0,0,0 	read integer value
601:     ST  0,9(5) 	read: store value
* -> while
* while: jump after body comes back here
* -> Op
* -> Id
602:     LD  0,8(5) 	load id value
* <- Id
603:     ST  0,0(6) 	op: push left
* -> Op
* -> Const
604:    LDC  0,0(0) 	load const
* <- Const
605:     ST  0,-1(6) 	op: push left
* -> Const
606:    LDC  0,1(0) 	load const
* <- Const
607:     LD  1,-1(6) 	op: load left
608:    SUB  0,1,0 	op -
* <- Op
609:     LD  1,0(6) 	op: load left
610:    SUB  0,1,0 	op !=
611:    JNE  0,2(7) 	br if true
612:    LDC  0,0(0) 	false case
613:    LDA  7,1(7) 	unconditional jmp
614:    LDC  0,1(0) 	true case
* <- Op
* while: jump to end belongs here
* -> assign
* -> Const
616:    LDC  0,0.0(0) 	load const
* <- Const
617:     ST  0,5(5) 	assign: store value
* <- assign
* -> switch
* -> Id
618:     LD  0,8(5) 	load id value
* <- Id
619:     ST  0,0(6) 	switch: save value
* switch: case
* -> Const
620:    LDC  0,1(0) 	load const
* <- Const
621:     LD  1,0(6) 	switch: load value
622:    SUB  0,1,0 	switch: compare
* -> assign
* -> Id
624:     LD  0,0(5) 	load id value
* <- Id
625:     ST  0,5(5) 	assign: store value
* <- assign
* -> assign
* -> Op
* -> Id
626:     LD  0,10(5) 	load id value
* <- Id
627:     ST  0,-1(6) 	op: push left
* -> Id
628:     LD  0,9(5) 	load id value
* <- Id
629:     LD  1,-1(6) 	op: load left
630:    ADD  0,1,0 	op +
* <- Op
631:     ST  0,10(5) 	assign: store value
* <- assign
623:    JNE  0,9(7) 	switch: jmp to next case
* switch: case
* -> Const
633:    LDC  0,2(0) 	load const
* <- Const
634:     LD  1,0(6) 	switch: load value
635:    SUB  0,1,0 	switch: compare
* -> assign
* -> Id
637:     LD  0,1(5) 	load id value
* <- Id
638:     ST  0,5(5) 	assign: store value
* <- assign
* -> assign
* -> Op
* -> Id
639:     LD  0,11(5) 	load id value
* <- Id
640:     ST  0,-1(6) 	op: push left
* -> Id
641:     LD  0,9(5) 	load id value
* <- Id
642:     LD  1,-1(6) 	op: load left
643:    ADD  0,1,0 	op +
* <- Op
644:     ST  0,11(5) 	assign: store value
* <- assign
636:    JNE  0,9(7) 	switch: jmp to next case
* switch: case
* -> Const
646:    LDC  0,3(0) 	load const
* <- Const
647:     LD  1,0(6) 	switch: load value
648:    SUB  0,1,0 	switch: compare
* -> assign
* -> Id
650:     LD  0,2(5) 	load id value
* <- Id
651:     ST  0,5(5) 	assign: store value
* <- assign
* -> assign
* -> Op
* -> Id
652:     LD  0,12(5) 	load id value
* <- Id
653:     ST  0,-1(6) 	op: push left
* -> Id
654:     LD  0,9(5) 	load id value
* <- Id
655:     LD  1,-1(6) 	op: load left
656:    ADD  0,1,0 	op +
* <- Op
657:     ST  0,12(5) 	assign: store value
* <- assign
649:    JNE  0,9(7) 	switch: jmp to next case
* switch: case
* -> Const
659:    LDC  0,4(0) 	load const
* <- Const
660:     LD  1,0(6) 	switch: load value
661:    SUB  0,1,0 	switch: compare
* -> assign
* -> Id
663:     LD  0,3(5) 	load id value
* <- Id
664:     ST  0,5(5) 	assign: store value
* <- assign
* -> assign
* -> Op
* -> Id
665:     LD  0,13(5) 	load id value
* <- Id
666:     ST  0,-1(6) 	op: push left
* -> Id
667:     LD  0,9(5) 	load id value
* <- Id
668:     LD  1,-1(6) 	op: load left
669:    ADD  0,1,0 	op +
* <- Op
670:     ST  0,13(5) 	assign: store value
* <- assign
662:    JNE  0,9(7) 	switch: jmp to next case
* switch: case
* -> Const
672:    LDC  0,5(0) 	load const
* <- Const
673:     LD  1,0(6) 	switch: load value
674:    SUB  0,1,0 	switch: compare
* -> assign
* -> Id
676:     LD  0,4(5) 	load id value
* <- Id
677:     ST  0,5(5) 	assign: store value
* <- assign
* -> assign
* -> Op
* -> Id
678:     LD  0,14(5) 	load id value
* <- Id
679:     ST  0,-1(6) 	op: push left
* -> Id
680:     LD  0,9(5) 	load id value
* <- Id
681:     LD  1,-1(6) 	op: load left
682:    ADD  0,1,0 	op +
* <- Op
683:     ST  0,14(5) 	assign: store value
* <- assign
675:    JNE  0,9(7) 	switch: jmp to next case
632:    LDA  7,52(7) 	switch: jmp to end
645:    LDA  7,39(7) 	switch: jmp to end
658:    LDA  7,26(7) 	switch: jmp to end
671:    LDA  7,13(7) 	switch: jmp to end
684:    LDA  7,0(7) 	switch: jmp to end
* <- switch
* -> assign
* -> Op
* -> Id
685:     LD  0,5(5) 	load id value
* <- Id
686:     ST  0,0(6) 	op: push left
* -> Id
687:     LD  0,9(5) 	load id value
688:    LDC  1,0.0(0) 	int -> float: load 0.0
689:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
690:     LD  1,0(6) 	op: load left
691:    MUL  0,1,0 	op *
* <- Op
692:     ST  0,6(5) 	assign: store value
* <- assign
* -> write string "  Venta -> clave: "
693:    LDC  0,32(0) 	load char " "
694:   OUTC  0,0,0 	write char
695:    LDC  0,32(0) 	load char " "
696:   OUTC  0,0,0 	write char
697:    LDC  0,86(0) 	load char "V"
698:   OUTC  0,0,0 	write char
699:    LDC  0,101(0) 	load char "e"
700:   OUTC  0,0,0 	write char
701:    LDC  0,110(0) 	load char "n"
702:   OUTC  0,0,0 	write char
703:    LDC  0,116(0) 	load char "t"
704:   OUTC  0,0,0 	write char
705:    LDC  0,97(0) 	load char "a"
706:   OUTC  0,0,0 	write char
707:    LDC  0,32(0) 	load char " "
708:   OUTC  0,0,0 	write char
709:    LDC  0,45(0) 	load char "-"
710:   OUTC  0,0,0 	write char
711:    LDC  0,62(0) 	load char ">"
712:   OUTC  0,0,0 	write char
713:    LDC  0,32(0) 	load char " "
714:   OUTC  0,0,0 	write char
715:    LDC  0,99(0) 	load char "c"
716:   OUTC  0,0,0 	write char
717:    LDC  0,108(0) 	load char "l"
718:   OUTC  0,0,0 	write char
719:    LDC  0,97(0) 	load char "a"
720:   OUTC  0,0,0 	write char
721:    LDC  0,118(0) 	load char "v"
722:   OUTC  0,0,0 	write char
723:    LDC  0,101(0) 	load char "e"
724:   OUTC  0,0,0 	write char
725:    LDC  0,58(0) 	load char ":"
726:   OUTC  0,0,0 	write char
727:    LDC  0,32(0) 	load char " "
728:   OUTC  0,0,0 	write char
* <- write string
* -> Id
729:     LD  0,8(5) 	load id value
* <- Id
730:    OUT  0,0,0 	write ac
* -> write string "  Venta -> cantidad: "
731:    LDC  0,32(0) 	load char " "
732:   OUTC  0,0,0 	write char
733:    LDC  0,32(0) 	load char " "
734:   OUTC  0,0,0 	write char
735:    LDC  0,86(0) 	load char "V"
736:   OUTC  0,0,0 	write char
737:    LDC  0,101(0) 	load char "e"
738:   OUTC  0,0,0 	write char
739:    LDC  0,110(0) 	load char "n"
740:   OUTC  0,0,0 	write char
741:    LDC  0,116(0) 	load char "t"
742:   OUTC  0,0,0 	write char
743:    LDC  0,97(0) 	load char "a"
744:   OUTC  0,0,0 	write char
745:    LDC  0,32(0) 	load char " "
746:   OUTC  0,0,0 	write char
747:    LDC  0,45(0) 	load char "-"
748:   OUTC  0,0,0 	write char
749:    LDC  0,62(0) 	load char ">"
750:   OUTC  0,0,0 	write char
751:    LDC  0,32(0) 	load char " "
752:   OUTC  0,0,0 	write char
753:    LDC  0,99(0) 	load char "c"
754:   OUTC  0,0,0 	write char
755:    LDC  0,97(0) 	load char "a"
756:   OUTC  0,0,0 	write char
757:    LDC  0,110(0) 	load char "n"
758:   OUTC  0,0,0 	write char
759:    LDC  0,116(0) 	load char "t"
760:   OUTC  0,0,0 	write char
761:    LDC  0,105(0) 	load char "i"
762:   OUTC  0,0,0 	write char
763:    LDC  0,100(0) 	load char "d"
764:   OUTC  0,0,0 	write char
765:    LDC  0,97(0) 	load char "a"
766:   OUTC  0,0,0 	write char
767:    LDC  0,100(0) 	load char "d"
768:   OUTC  0,0,0 	write char
769:    LDC  0,58(0) 	load char ":"
770:   OUTC  0,0,0 	write char
771:    LDC  0,32(0) 	load char " "
772:   OUTC  0,0,0 	write char
* <- write string
* -> Id
773:     LD  0,9(5) 	load id value
* <- Id
774:    OUT  0,0,0 	write ac
* -> write string "  Venta -> importe: $"
775:    LDC  0,32(0) 	load char " "
776:   OUTC  0,0,0 	write char
777:    LDC  0,32(0) 	load char " "
778:   OUTC  0,0,0 	write char
779:    LDC  0,86(0) 	load char "V"
780:   OUTC  0,0,0 	write char
781:    LDC  0,101(0) 	load char "e"
782:   OUTC  0,0,0 	write char
783:    LDC  0,110(0) 	load char "n"
784:   OUTC  0,0,0 	write char
785:    LDC  0,116(0) 	load char "t"
786:   OUTC  0,0,0 	write char
787:    LDC  0,97(0) 	load char "a"
788:   OUTC  0,0,0 	write char
789:    LDC  0,32(0) 	load char " "
790:   OUTC  0,0,0 	write char
791:    LDC  0,45(0) 	load char "-"
792:   OUTC  0,0,0 	write char
793:    LDC  0,62(0) 	load char ">"
794:   OUTC  0,0,0 	write char
795:    LDC  0,32(0) 	load char " "
796:   OUTC  0,0,0 	write char
797:    LDC  0,105(0) 	load char "i"
798:   OUTC  0,0,0 	write char
799:    LDC  0,109(0) 	load char "m"
800:   OUTC  0,0,0 	write char
801:    LDC  0,112(0) 	load char "p"
802:   OUTC  0,0,0 	write char
803:    LDC  0,111(0) 	load char "o"
804:   OUTC  0,0,0 	write char
805:    LDC  0,114(0) 	load char "r"
806:   OUTC  0,0,0 	write char
807:    LDC  0,116(0) 	load char "t"
808:   OUTC  0,0,0 	write char
809:    LDC  0,101(0) 	load char "e"
810:   OUTC  0,0,0 	write char
811:    LDC  0,58(0) 	load char ":"
812:   OUTC  0,0,0 	write char
813:    LDC  0,32(0) 	load char " "
814:   OUTC  0,0,0 	write char
815:    LDC  0,36(0) 	load char "$"
816:   OUTC  0,0,0 	write char
* <- write string
* -> Id
817:     LD  0,6(5) 	load id value
* <- Id
818:    OUT  0,0,0 	write ac
* -> assign
* -> Op
* -> Id
819:     LD  0,7(5) 	load id value
* <- Id
820:     ST  0,0(6) 	op: push left
* -> Id
821:     LD  0,6(5) 	load id value
* <- Id
822:     LD  1,0(6) 	op: load left
823:    ADD  0,1,0 	op +
* <- Op
824:     ST  0,7(5) 	assign: store value
* <- assign
* -> write string "Clave de la venta: "
825:    LDC  0,67(0) 	load char "C"
826:   OUTC  0,0,0 	write char
827:    LDC  0,108(0) 	load char "l"
828:   OUTC  0,0,0 	write char
829:    LDC  0,97(0) 	load char "a"
830:   OUTC  0,0,0 	write char
831:    LDC  0,118(0) 	load char "v"
832:   OUTC  0,0,0 	write char
833:    LDC  0,101(0) 	load char "e"
834:   OUTC  0,0,0 	write char
835:    LDC  0,32(0) 	load char " "
836:   OUTC  0,0,0 	write char
837:    LDC  0,100(0) 	load char "d"
838:   OUTC  0,0,0 	write char
839:    LDC  0,101(0) 	load char "e"
840:   OUTC  0,0,0 	write char
841:    LDC  0,32(0) 	load char " "
842:   OUTC  0,0,0 	write char
843:    LDC  0,108(0) 	load char "l"
844:   OUTC  0,0,0 	write char
845:    LDC  0,97(0) 	load char "a"
846:   OUTC  0,0,0 	write char
847:    LDC  0,32(0) 	load char " "
848:   OUTC  0,0,0 	write char
849:    LDC  0,118(0) 	load char "v"
850:   OUTC  0,0,0 	write char
851:    LDC  0,101(0) 	load char "e"
852:   OUTC  0,0,0 	write char
853:    LDC  0,110(0) 	load char "n"
854:   OUTC  0,0,0 	write char
855:    LDC  0,116(0) 	load char "t"
856:   OUTC  0,0,0 	write char
857:    LDC  0,97(0) 	load char "a"
858:   OUTC  0,0,0 	write char
859:    LDC  0,58(0) 	load char ":"
860:   OUTC  0,0,0 	write char
861:    LDC  0,32(0) 	load char " "
862:   OUTC  0,0,0 	write char
* <- write string
863:     IN  0,0,0 	read integer value
864:     ST  0,8(5) 	read: store value
* -> write string "Cantidad de boletos: "
865:    LDC  0,67(0) 	load char "C"
866:   OUTC  0,0,0 	write char
867:    LDC  0,97(0) 	load char "a"
868:   OUTC  0,0,0 	write char
869:    LDC  0,110(0) 	load char "n"
870:   OUTC  0,0,0 	write char
871:    LDC  0,116(0) 	load char "t"
872:   OUTC  0,0,0 	write char
873:    LDC  0,105(0) 	load char "i"
874:   OUTC  0,0,0 	write char
875:    LDC  0,100(0) 	load char "d"
876:   OUTC  0,0,0 	write char
877:    LDC  0,97(0) 	load char "a"
878:   OUTC  0,0,0 	write char
879:    LDC  0,100(0) 	load char "d"
880:   OUTC  0,0,0 	write char
881:    LDC  0,32(0) 	load char " "
882:   OUTC  0,0,0 	write char
883:    LDC  0,100(0) 	load char "d"
884:   OUTC  0,0,0 	write char
885:    LDC  0,101(0) 	load char "e"
886:   OUTC  0,0,0 	write char
887:    LDC  0,32(0) 	load char " "
888:   OUTC  0,0,0 	write char
889:    LDC  0,98(0) 	load char "b"
890:   OUTC  0,0,0 	write char
891:    LDC  0,111(0) 	load char "o"
892:   OUTC  0,0,0 	write char
893:    LDC  0,108(0) 	load char "l"
894:   OUTC  0,0,0 	write char
895:    LDC  0,101(0) 	load char "e"
896:   OUTC  0,0,0 	write char
897:    LDC  0,116(0) 	load char "t"
898:   OUTC  0,0,0 	write char
899:    LDC  0,111(0) 	load char "o"
900:   OUTC  0,0,0 	write char
901:    LDC  0,115(0) 	load char "s"
902:   OUTC  0,0,0 	write char
903:    LDC  0,58(0) 	load char ":"
904:   OUTC  0,0,0 	write char
905:    LDC  0,32(0) 	load char " "
906:   OUTC  0,0,0 	write char
* <- write string
907:     IN  0,0,0 	read integer value
908:     ST  0,9(5) 	read: store value
909:    LDA  7,-308(7) 	while: jmp back to test
615:    JEQ  0,294(7) 	while: jmp to end
* <- while
* -> write string "Boletos vendidos localidad 1: "
910:    LDC  0,66(0) 	load char "B"
911:   OUTC  0,0,0 	write char
912:    LDC  0,111(0) 	load char "o"
913:   OUTC  0,0,0 	write char
914:    LDC  0,108(0) 	load char "l"
915:   OUTC  0,0,0 	write char
916:    LDC  0,101(0) 	load char "e"
917:   OUTC  0,0,0 	write char
918:    LDC  0,116(0) 	load char "t"
919:   OUTC  0,0,0 	write char
920:    LDC  0,111(0) 	load char "o"
921:   OUTC  0,0,0 	write char
922:    LDC  0,115(0) 	load char "s"
923:   OUTC  0,0,0 	write char
924:    LDC  0,32(0) 	load char " "
925:   OUTC  0,0,0 	write char
926:    LDC  0,118(0) 	load char "v"
927:   OUTC  0,0,0 	write char
928:    LDC  0,101(0) 	load char "e"
929:   OUTC  0,0,0 	write char
930:    LDC  0,110(0) 	load char "n"
931:   OUTC  0,0,0 	write char
932:    LDC  0,100(0) 	load char "d"
933:   OUTC  0,0,0 	write char
934:    LDC  0,105(0) 	load char "i"
935:   OUTC  0,0,0 	write char
936:    LDC  0,100(0) 	load char "d"
937:   OUTC  0,0,0 	write char
938:    LDC  0,111(0) 	load char "o"
939:   OUTC  0,0,0 	write char
940:    LDC  0,115(0) 	load char "s"
941:   OUTC  0,0,0 	write char
942:    LDC  0,32(0) 	load char " "
943:   OUTC  0,0,0 	write char
944:    LDC  0,108(0) 	load char "l"
945:   OUTC  0,0,0 	write char
946:    LDC  0,111(0) 	load char "o"
947:   OUTC  0,0,0 	write char
948:    LDC  0,99(0) 	load char "c"
949:   OUTC  0,0,0 	write char
950:    LDC  0,97(0) 	load char "a"
951:   OUTC  0,0,0 	write char
952:    LDC  0,108(0) 	load char "l"
953:   OUTC  0,0,0 	write char
954:    LDC  0,105(0) 	load char "i"
955:   OUTC  0,0,0 	write char
956:    LDC  0,100(0) 	load char "d"
957:   OUTC  0,0,0 	write char
958:    LDC  0,97(0) 	load char "a"
959:   OUTC  0,0,0 	write char
960:    LDC  0,100(0) 	load char "d"
961:   OUTC  0,0,0 	write char
962:    LDC  0,32(0) 	load char " "
963:   OUTC  0,0,0 	write char
964:    LDC  0,49(0) 	load char "1"
965:   OUTC  0,0,0 	write char
966:    LDC  0,58(0) 	load char ":"
967:   OUTC  0,0,0 	write char
968:    LDC  0,32(0) 	load char " "
969:   OUTC  0,0,0 	write char
* <- write string
* -> Id
970:     LD  0,10(5) 	load id value
* <- Id
971:    OUT  0,0,0 	write ac
* -> write string "Boletos vendidos localidad 2: "
972:    LDC  0,66(0) 	load char "B"
973:   OUTC  0,0,0 	write char
974:    LDC  0,111(0) 	load char "o"
975:   OUTC  0,0,0 	write char
976:    LDC  0,108(0) 	load char "l"
977:   OUTC  0,0,0 	write char
978:    LDC  0,101(0) 	load char "e"
979:   OUTC  0,0,0 	write char
980:    LDC  0,116(0) 	load char "t"
981:   OUTC  0,0,0 	write char
982:    LDC  0,111(0) 	load char "o"
983:   OUTC  0,0,0 	write char
984:    LDC  0,115(0) 	load char "s"
985:   OUTC  0,0,0 	write char
986:    LDC  0,32(0) 	load char " "
987:   OUTC  0,0,0 	write char
988:    LDC  0,118(0) 	load char "v"
989:   OUTC  0,0,0 	write char
990:    LDC  0,101(0) 	load char "e"
991:   OUTC  0,0,0 	write char
992:    LDC  0,110(0) 	load char "n"
993:   OUTC  0,0,0 	write char
994:    LDC  0,100(0) 	load char "d"
995:   OUTC  0,0,0 	write char
996:    LDC  0,105(0) 	load char "i"
997:   OUTC  0,0,0 	write char
998:    LDC  0,100(0) 	load char "d"
999:   OUTC  0,0,0 	write char
1000:    LDC  0,111(0) 	load char "o"
1001:   OUTC  0,0,0 	write char
1002:    LDC  0,115(0) 	load char "s"
1003:   OUTC  0,0,0 	write char
1004:    LDC  0,32(0) 	load char " "
1005:   OUTC  0,0,0 	write char
1006:    LDC  0,108(0) 	load char "l"
1007:   OUTC  0,0,0 	write char
1008:    LDC  0,111(0) 	load char "o"
1009:   OUTC  0,0,0 	write char
1010:    LDC  0,99(0) 	load char "c"
1011:   OUTC  0,0,0 	write char
1012:    LDC  0,97(0) 	load char "a"
1013:   OUTC  0,0,0 	write char
1014:    LDC  0,108(0) 	load char "l"
1015:   OUTC  0,0,0 	write char
1016:    LDC  0,105(0) 	load char "i"
1017:   OUTC  0,0,0 	write char
1018:    LDC  0,100(0) 	load char "d"
1019:   OUTC  0,0,0 	write char
1020:    LDC  0,97(0) 	load char "a"
1021:   OUTC  0,0,0 	write char
1022:    LDC  0,100(0) 	load char "d"
1023:   OUTC  0,0,0 	write char
1024:    LDC  0,32(0) 	load char " "
1025:   OUTC  0,0,0 	write char
1026:    LDC  0,50(0) 	load char "2"
1027:   OUTC  0,0,0 	write char
1028:    LDC  0,58(0) 	load char ":"
1029:   OUTC  0,0,0 	write char
1030:    LDC  0,32(0) 	load char " "
1031:   OUTC  0,0,0 	write char
* <- write string
* -> Id
1032:     LD  0,11(5) 	load id value
* <- Id
1033:    OUT  0,0,0 	write ac
* -> write string "Boletos vendidos localidad 3: "
1034:    LDC  0,66(0) 	load char "B"
1035:   OUTC  0,0,0 	write char
1036:    LDC  0,111(0) 	load char "o"
1037:   OUTC  0,0,0 	write char
1038:    LDC  0,108(0) 	load char "l"
1039:   OUTC  0,0,0 	write char
1040:    LDC  0,101(0) 	load char "e"
1041:   OUTC  0,0,0 	write char
1042:    LDC  0,116(0) 	load char "t"
1043:   OUTC  0,0,0 	write char
1044:    LDC  0,111(0) 	load char "o"
1045:   OUTC  0,0,0 	write char
1046:    LDC  0,115(0) 	load char "s"
1047:   OUTC  0,0,0 	write char
1048:    LDC  0,32(0) 	load char " "
1049:   OUTC  0,0,0 	write char
1050:    LDC  0,118(0) 	load char "v"
1051:   OUTC  0,0,0 	write char
1052:    LDC  0,101(0) 	load char "e"
1053:   OUTC  0,0,0 	write char
1054:    LDC  0,110(0) 	load char "n"
1055:   OUTC  0,0,0 	write char
1056:    LDC  0,100(0) 	load char "d"
1057:   OUTC  0,0,0 	write char
1058:    LDC  0,105(0) 	load char "i"
1059:   OUTC  0,0,0 	write char
1060:    LDC  0,100(0) 	load char "d"
1061:   OUTC  0,0,0 	write char
1062:    LDC  0,111(0) 	load char "o"
1063:   OUTC  0,0,0 	write char
1064:    LDC  0,115(0) 	load char "s"
1065:   OUTC  0,0,0 	write char
1066:    LDC  0,32(0) 	load char " "
1067:   OUTC  0,0,0 	write char
1068:    LDC  0,108(0) 	load char "l"
1069:   OUTC  0,0,0 	write char
1070:    LDC  0,111(0) 	load char "o"
1071:   OUTC  0,0,0 	write char
1072:    LDC  0,99(0) 	load char "c"
1073:   OUTC  0,0,0 	write char
1074:    LDC  0,97(0) 	load char "a"
1075:   OUTC  0,0,0 	write char
1076:    LDC  0,108(0) 	load char "l"
1077:   OUTC  0,0,0 	write char
1078:    LDC  0,105(0) 	load char "i"
1079:   OUTC  0,0,0 	write char
1080:    LDC  0,100(0) 	load char "d"
1081:   OUTC  0,0,0 	write char
1082:    LDC  0,97(0) 	load char "a"
1083:   OUTC  0,0,0 	write char
1084:    LDC  0,100(0) 	load char "d"
1085:   OUTC  0,0,0 	write char
1086:    LDC  0,32(0) 	load char " "
1087:   OUTC  0,0,0 	write char
1088:    LDC  0,51(0) 	load char "3"
1089:   OUTC  0,0,0 	write char
1090:    LDC  0,58(0) 	load char ":"
1091:   OUTC  0,0,0 	write char
1092:    LDC  0,32(0) 	load char " "
1093:   OUTC  0,0,0 	write char
* <- write string
* -> Id
1094:     LD  0,12(5) 	load id value
* <- Id
1095:    OUT  0,0,0 	write ac
* -> write string "Boletos vendidos localidad 4: "
1096:    LDC  0,66(0) 	load char "B"
1097:   OUTC  0,0,0 	write char
1098:    LDC  0,111(0) 	load char "o"
1099:   OUTC  0,0,0 	write char
1100:    LDC  0,108(0) 	load char "l"
1101:   OUTC  0,0,0 	write char
1102:    LDC  0,101(0) 	load char "e"
1103:   OUTC  0,0,0 	write char
1104:    LDC  0,116(0) 	load char "t"
1105:   OUTC  0,0,0 	write char
1106:    LDC  0,111(0) 	load char "o"
1107:   OUTC  0,0,0 	write char
1108:    LDC  0,115(0) 	load char "s"
1109:   OUTC  0,0,0 	write char
1110:    LDC  0,32(0) 	load char " "
1111:   OUTC  0,0,0 	write char
1112:    LDC  0,118(0) 	load char "v"
1113:   OUTC  0,0,0 	write char
1114:    LDC  0,101(0) 	load char "e"
1115:   OUTC  0,0,0 	write char
1116:    LDC  0,110(0) 	load char "n"
1117:   OUTC  0,0,0 	write char
1118:    LDC  0,100(0) 	load char "d"
1119:   OUTC  0,0,0 	write char
1120:    LDC  0,105(0) 	load char "i"
1121:   OUTC  0,0,0 	write char
1122:    LDC  0,100(0) 	load char "d"
1123:   OUTC  0,0,0 	write char
1124:    LDC  0,111(0) 	load char "o"
1125:   OUTC  0,0,0 	write char
1126:    LDC  0,115(0) 	load char "s"
1127:   OUTC  0,0,0 	write char
1128:    LDC  0,32(0) 	load char " "
1129:   OUTC  0,0,0 	write char
1130:    LDC  0,108(0) 	load char "l"
1131:   OUTC  0,0,0 	write char
1132:    LDC  0,111(0) 	load char "o"
1133:   OUTC  0,0,0 	write char
1134:    LDC  0,99(0) 	load char "c"
1135:   OUTC  0,0,0 	write char
1136:    LDC  0,97(0) 	load char "a"
1137:   OUTC  0,0,0 	write char
1138:    LDC  0,108(0) 	load char "l"
1139:   OUTC  0,0,0 	write char
1140:    LDC  0,105(0) 	load char "i"
1141:   OUTC  0,0,0 	write char
1142:    LDC  0,100(0) 	load char "d"
1143:   OUTC  0,0,0 	write char
1144:    LDC  0,97(0) 	load char "a"
1145:   OUTC  0,0,0 	write char
1146:    LDC  0,100(0) 	load char "d"
1147:   OUTC  0,0,0 	write char
1148:    LDC  0,32(0) 	load char " "
1149:   OUTC  0,0,0 	write char
1150:    LDC  0,52(0) 	load char "4"
1151:   OUTC  0,0,0 	write char
1152:    LDC  0,58(0) 	load char ":"
1153:   OUTC  0,0,0 	write char
1154:    LDC  0,32(0) 	load char " "
1155:   OUTC  0,0,0 	write char
* <- write string
* -> Id
1156:     LD  0,13(5) 	load id value
* <- Id
1157:    OUT  0,0,0 	write ac
* -> write string "Boletos vendidos localidad 5: "
1158:    LDC  0,66(0) 	load char "B"
1159:   OUTC  0,0,0 	write char
1160:    LDC  0,111(0) 	load char "o"
1161:   OUTC  0,0,0 	write char
1162:    LDC  0,108(0) 	load char "l"
1163:   OUTC  0,0,0 	write char
1164:    LDC  0,101(0) 	load char "e"
1165:   OUTC  0,0,0 	write char
1166:    LDC  0,116(0) 	load char "t"
1167:   OUTC  0,0,0 	write char
1168:    LDC  0,111(0) 	load char "o"
1169:   OUTC  0,0,0 	write char
1170:    LDC  0,115(0) 	load char "s"
1171:   OUTC  0,0,0 	write char
1172:    LDC  0,32(0) 	load char " "
1173:   OUTC  0,0,0 	write char
1174:    LDC  0,118(0) 	load char "v"
1175:   OUTC  0,0,0 	write char
1176:    LDC  0,101(0) 	load char "e"
1177:   OUTC  0,0,0 	write char
1178:    LDC  0,110(0) 	load char "n"
1179:   OUTC  0,0,0 	write char
1180:    LDC  0,100(0) 	load char "d"
1181:   OUTC  0,0,0 	write char
1182:    LDC  0,105(0) 	load char "i"
1183:   OUTC  0,0,0 	write char
1184:    LDC  0,100(0) 	load char "d"
1185:   OUTC  0,0,0 	write char
1186:    LDC  0,111(0) 	load char "o"
1187:   OUTC  0,0,0 	write char
1188:    LDC  0,115(0) 	load char "s"
1189:   OUTC  0,0,0 	write char
1190:    LDC  0,32(0) 	load char " "
1191:   OUTC  0,0,0 	write char
1192:    LDC  0,108(0) 	load char "l"
1193:   OUTC  0,0,0 	write char
1194:    LDC  0,111(0) 	load char "o"
1195:   OUTC  0,0,0 	write char
1196:    LDC  0,99(0) 	load char "c"
1197:   OUTC  0,0,0 	write char
1198:    LDC  0,97(0) 	load char "a"
1199:   OUTC  0,0,0 	write char
1200:    LDC  0,108(0) 	load char "l"
1201:   OUTC  0,0,0 	write char
1202:    LDC  0,105(0) 	load char "i"
1203:   OUTC  0,0,0 	write char
1204:    LDC  0,100(0) 	load char "d"
1205:   OUTC  0,0,0 	write char
1206:    LDC  0,97(0) 	load char "a"
1207:   OUTC  0,0,0 	write char
1208:    LDC  0,100(0) 	load char "d"
1209:   OUTC  0,0,0 	write char
1210:    LDC  0,32(0) 	load char " "
1211:   OUTC  0,0,0 	write char
1212:    LDC  0,53(0) 	load char "5"
1213:   OUTC  0,0,0 	write char
1214:    LDC  0,58(0) 	load char ":"
1215:   OUTC  0,0,0 	write char
1216:    LDC  0,32(0) 	load char " "
1217:   OUTC  0,0,0 	write char
* <- write string
* -> Id
1218:     LD  0,14(5) 	load id value
* <- Id
1219:    OUT  0,0,0 	write ac
* -> write string "Recaudacion total del estadio: $"
1220:    LDC  0,82(0) 	load char "R"
1221:   OUTC  0,0,0 	write char
1222:    LDC  0,101(0) 	load char "e"
1223:   OUTC  0,0,0 	write char
1224:    LDC  0,99(0) 	load char "c"
1225:   OUTC  0,0,0 	write char
1226:    LDC  0,97(0) 	load char "a"
1227:   OUTC  0,0,0 	write char
1228:    LDC  0,117(0) 	load char "u"
1229:   OUTC  0,0,0 	write char
1230:    LDC  0,100(0) 	load char "d"
1231:   OUTC  0,0,0 	write char
1232:    LDC  0,97(0) 	load char "a"
1233:   OUTC  0,0,0 	write char
1234:    LDC  0,99(0) 	load char "c"
1235:   OUTC  0,0,0 	write char
1236:    LDC  0,105(0) 	load char "i"
1237:   OUTC  0,0,0 	write char
1238:    LDC  0,111(0) 	load char "o"
1239:   OUTC  0,0,0 	write char
1240:    LDC  0,110(0) 	load char "n"
1241:   OUTC  0,0,0 	write char
1242:    LDC  0,32(0) 	load char " "
1243:   OUTC  0,0,0 	write char
1244:    LDC  0,116(0) 	load char "t"
1245:   OUTC  0,0,0 	write char
1246:    LDC  0,111(0) 	load char "o"
1247:   OUTC  0,0,0 	write char
1248:    LDC  0,116(0) 	load char "t"
1249:   OUTC  0,0,0 	write char
1250:    LDC  0,97(0) 	load char "a"
1251:   OUTC  0,0,0 	write char
1252:    LDC  0,108(0) 	load char "l"
1253:   OUTC  0,0,0 	write char
1254:    LDC  0,32(0) 	load char " "
1255:   OUTC  0,0,0 	write char
1256:    LDC  0,100(0) 	load char "d"
1257:   OUTC  0,0,0 	write char
1258:    LDC  0,101(0) 	load char "e"
1259:   OUTC  0,0,0 	write char
1260:    LDC  0,108(0) 	load char "l"
1261:   OUTC  0,0,0 	write char
1262:    LDC  0,32(0) 	load char " "
1263:   OUTC  0,0,0 	write char
1264:    LDC  0,101(0) 	load char "e"
1265:   OUTC  0,0,0 	write char
1266:    LDC  0,115(0) 	load char "s"
1267:   OUTC  0,0,0 	write char
1268:    LDC  0,116(0) 	load char "t"
1269:   OUTC  0,0,0 	write char
1270:    LDC  0,97(0) 	load char "a"
1271:   OUTC  0,0,0 	write char
1272:    LDC  0,100(0) 	load char "d"
1273:   OUTC  0,0,0 	write char
1274:    LDC  0,105(0) 	load char "i"
1275:   OUTC  0,0,0 	write char
1276:    LDC  0,111(0) 	load char "o"
1277:   OUTC  0,0,0 	write char
1278:    LDC  0,58(0) 	load char ":"
1279:   OUTC  0,0,0 	write char
1280:    LDC  0,32(0) 	load char " "
1281:   OUTC  0,0,0 	write char
1282:    LDC  0,36(0) 	load char "$"
1283:   OUTC  0,0,0 	write char
* <- write string
* -> Id
1284:     LD  0,7(5) 	load id value
* <- Id
1285:    OUT  0,0,0 	write ac
* End of execution.
1286:   HALT  0,0,0 	
