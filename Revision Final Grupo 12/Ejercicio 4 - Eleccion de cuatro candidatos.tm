* Compilacion a codigo TM
* File: Ejercicio 4 - Eleccion de cuatro candidatos.tm
* Standard prelude:
  0:     LD  6,0(0) 	load maxaddress from location 0
  1:     ST  0,0(0) 	clear location 0
* End of standard prelude.
* declaracion int: voto -> 0(5)
* declaracion int: c1 -> 1(5)
* declaracion int: c2 -> 2(5)
* declaracion int: c3 -> 3(5)
* declaracion int: c4 -> 4(5)
* declaracion int: total -> 5(5)
* declaracion float: porcentaje -> 6(5)
* -> write string "=== Ejercicio 4: Eleccion de cuatro candidatos ===\n"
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
 30:    LDC  0,52(0) 	load char "4"
 31:   OUTC  0,0,0 	write char
 32:    LDC  0,58(0) 	load char ":"
 33:   OUTC  0,0,0 	write char
 34:    LDC  0,32(0) 	load char " "
 35:   OUTC  0,0,0 	write char
 36:    LDC  0,69(0) 	load char "E"
 37:   OUTC  0,0,0 	write char
 38:    LDC  0,108(0) 	load char "l"
 39:   OUTC  0,0,0 	write char
 40:    LDC  0,101(0) 	load char "e"
 41:   OUTC  0,0,0 	write char
 42:    LDC  0,99(0) 	load char "c"
 43:   OUTC  0,0,0 	write char
 44:    LDC  0,99(0) 	load char "c"
 45:   OUTC  0,0,0 	write char
 46:    LDC  0,105(0) 	load char "i"
 47:   OUTC  0,0,0 	write char
 48:    LDC  0,111(0) 	load char "o"
 49:   OUTC  0,0,0 	write char
 50:    LDC  0,110(0) 	load char "n"
 51:   OUTC  0,0,0 	write char
 52:    LDC  0,32(0) 	load char " "
 53:   OUTC  0,0,0 	write char
 54:    LDC  0,100(0) 	load char "d"
 55:   OUTC  0,0,0 	write char
 56:    LDC  0,101(0) 	load char "e"
 57:   OUTC  0,0,0 	write char
 58:    LDC  0,32(0) 	load char " "
 59:   OUTC  0,0,0 	write char
 60:    LDC  0,99(0) 	load char "c"
 61:   OUTC  0,0,0 	write char
 62:    LDC  0,117(0) 	load char "u"
 63:   OUTC  0,0,0 	write char
 64:    LDC  0,97(0) 	load char "a"
 65:   OUTC  0,0,0 	write char
 66:    LDC  0,116(0) 	load char "t"
 67:   OUTC  0,0,0 	write char
 68:    LDC  0,114(0) 	load char "r"
 69:   OUTC  0,0,0 	write char
 70:    LDC  0,111(0) 	load char "o"
 71:   OUTC  0,0,0 	write char
 72:    LDC  0,32(0) 	load char " "
 73:   OUTC  0,0,0 	write char
 74:    LDC  0,99(0) 	load char "c"
 75:   OUTC  0,0,0 	write char
 76:    LDC  0,97(0) 	load char "a"
 77:   OUTC  0,0,0 	write char
 78:    LDC  0,110(0) 	load char "n"
 79:   OUTC  0,0,0 	write char
 80:    LDC  0,100(0) 	load char "d"
 81:   OUTC  0,0,0 	write char
 82:    LDC  0,105(0) 	load char "i"
 83:   OUTC  0,0,0 	write char
 84:    LDC  0,100(0) 	load char "d"
 85:   OUTC  0,0,0 	write char
 86:    LDC  0,97(0) 	load char "a"
 87:   OUTC  0,0,0 	write char
 88:    LDC  0,116(0) 	load char "t"
 89:   OUTC  0,0,0 	write char
 90:    LDC  0,111(0) 	load char "o"
 91:   OUTC  0,0,0 	write char
 92:    LDC  0,115(0) 	load char "s"
 93:   OUTC  0,0,0 	write char
 94:    LDC  0,32(0) 	load char " "
 95:   OUTC  0,0,0 	write char
 96:    LDC  0,61(0) 	load char "="
 97:   OUTC  0,0,0 	write char
 98:    LDC  0,61(0) 	load char "="
 99:   OUTC  0,0,0 	write char
100:    LDC  0,61(0) 	load char "="
101:   OUTC  0,0,0 	write char
102:    LDC  0,10(0) 	load char "\n"
103:   OUTC  0,0,0 	write char
* <- write string
* -> write string "Capture los votos (1 a 4), uno por uno. Termine con 0.\n"
104:    LDC  0,67(0) 	load char "C"
105:   OUTC  0,0,0 	write char
106:    LDC  0,97(0) 	load char "a"
107:   OUTC  0,0,0 	write char
108:    LDC  0,112(0) 	load char "p"
109:   OUTC  0,0,0 	write char
110:    LDC  0,116(0) 	load char "t"
111:   OUTC  0,0,0 	write char
112:    LDC  0,117(0) 	load char "u"
113:   OUTC  0,0,0 	write char
114:    LDC  0,114(0) 	load char "r"
115:   OUTC  0,0,0 	write char
116:    LDC  0,101(0) 	load char "e"
117:   OUTC  0,0,0 	write char
118:    LDC  0,32(0) 	load char " "
119:   OUTC  0,0,0 	write char
120:    LDC  0,108(0) 	load char "l"
121:   OUTC  0,0,0 	write char
122:    LDC  0,111(0) 	load char "o"
123:   OUTC  0,0,0 	write char
124:    LDC  0,115(0) 	load char "s"
125:   OUTC  0,0,0 	write char
126:    LDC  0,32(0) 	load char " "
127:   OUTC  0,0,0 	write char
128:    LDC  0,118(0) 	load char "v"
129:   OUTC  0,0,0 	write char
130:    LDC  0,111(0) 	load char "o"
131:   OUTC  0,0,0 	write char
132:    LDC  0,116(0) 	load char "t"
133:   OUTC  0,0,0 	write char
134:    LDC  0,111(0) 	load char "o"
135:   OUTC  0,0,0 	write char
136:    LDC  0,115(0) 	load char "s"
137:   OUTC  0,0,0 	write char
138:    LDC  0,32(0) 	load char " "
139:   OUTC  0,0,0 	write char
140:    LDC  0,40(0) 	load char "("
141:   OUTC  0,0,0 	write char
142:    LDC  0,49(0) 	load char "1"
143:   OUTC  0,0,0 	write char
144:    LDC  0,32(0) 	load char " "
145:   OUTC  0,0,0 	write char
146:    LDC  0,97(0) 	load char "a"
147:   OUTC  0,0,0 	write char
148:    LDC  0,32(0) 	load char " "
149:   OUTC  0,0,0 	write char
150:    LDC  0,52(0) 	load char "4"
151:   OUTC  0,0,0 	write char
152:    LDC  0,41(0) 	load char ")"
153:   OUTC  0,0,0 	write char
154:    LDC  0,44(0) 	load char ","
155:   OUTC  0,0,0 	write char
156:    LDC  0,32(0) 	load char " "
157:   OUTC  0,0,0 	write char
158:    LDC  0,117(0) 	load char "u"
159:   OUTC  0,0,0 	write char
160:    LDC  0,110(0) 	load char "n"
161:   OUTC  0,0,0 	write char
162:    LDC  0,111(0) 	load char "o"
163:   OUTC  0,0,0 	write char
164:    LDC  0,32(0) 	load char " "
165:   OUTC  0,0,0 	write char
166:    LDC  0,112(0) 	load char "p"
167:   OUTC  0,0,0 	write char
168:    LDC  0,111(0) 	load char "o"
169:   OUTC  0,0,0 	write char
170:    LDC  0,114(0) 	load char "r"
171:   OUTC  0,0,0 	write char
172:    LDC  0,32(0) 	load char " "
173:   OUTC  0,0,0 	write char
174:    LDC  0,117(0) 	load char "u"
175:   OUTC  0,0,0 	write char
176:    LDC  0,110(0) 	load char "n"
177:   OUTC  0,0,0 	write char
178:    LDC  0,111(0) 	load char "o"
179:   OUTC  0,0,0 	write char
180:    LDC  0,46(0) 	load char "."
181:   OUTC  0,0,0 	write char
182:    LDC  0,32(0) 	load char " "
183:   OUTC  0,0,0 	write char
184:    LDC  0,84(0) 	load char "T"
185:   OUTC  0,0,0 	write char
186:    LDC  0,101(0) 	load char "e"
187:   OUTC  0,0,0 	write char
188:    LDC  0,114(0) 	load char "r"
189:   OUTC  0,0,0 	write char
190:    LDC  0,109(0) 	load char "m"
191:   OUTC  0,0,0 	write char
192:    LDC  0,105(0) 	load char "i"
193:   OUTC  0,0,0 	write char
194:    LDC  0,110(0) 	load char "n"
195:   OUTC  0,0,0 	write char
196:    LDC  0,101(0) 	load char "e"
197:   OUTC  0,0,0 	write char
198:    LDC  0,32(0) 	load char " "
199:   OUTC  0,0,0 	write char
200:    LDC  0,99(0) 	load char "c"
201:   OUTC  0,0,0 	write char
202:    LDC  0,111(0) 	load char "o"
203:   OUTC  0,0,0 	write char
204:    LDC  0,110(0) 	load char "n"
205:   OUTC  0,0,0 	write char
206:    LDC  0,32(0) 	load char " "
207:   OUTC  0,0,0 	write char
208:    LDC  0,48(0) 	load char "0"
209:   OUTC  0,0,0 	write char
210:    LDC  0,46(0) 	load char "."
211:   OUTC  0,0,0 	write char
212:    LDC  0,10(0) 	load char "\n"
213:   OUTC  0,0,0 	write char
* <- write string
* -> assign
* -> Const
214:    LDC  0,0(0) 	load const
* <- Const
215:     ST  0,1(5) 	assign: store value
* <- assign
* -> assign
* -> Const
216:    LDC  0,0(0) 	load const
* <- Const
217:     ST  0,2(5) 	assign: store value
* <- assign
* -> assign
* -> Const
218:    LDC  0,0(0) 	load const
* <- Const
219:     ST  0,3(5) 	assign: store value
* <- assign
* -> assign
* -> Const
220:    LDC  0,0(0) 	load const
* <- Const
221:     ST  0,4(5) 	assign: store value
* <- assign
* -> write string "Voto: "
222:    LDC  0,86(0) 	load char "V"
223:   OUTC  0,0,0 	write char
224:    LDC  0,111(0) 	load char "o"
225:   OUTC  0,0,0 	write char
226:    LDC  0,116(0) 	load char "t"
227:   OUTC  0,0,0 	write char
228:    LDC  0,111(0) 	load char "o"
229:   OUTC  0,0,0 	write char
230:    LDC  0,58(0) 	load char ":"
231:   OUTC  0,0,0 	write char
232:    LDC  0,32(0) 	load char " "
233:   OUTC  0,0,0 	write char
* <- write string
234:     IN  0,0,0 	read integer value
235:     ST  0,0(5) 	read: store value
* -> while
* while: jump after body comes back here
* -> Op
* -> Id
236:     LD  0,0(5) 	load id value
* <- Id
237:     ST  0,0(6) 	op: push left
* -> Const
238:    LDC  0,0(0) 	load const
* <- Const
239:     LD  1,0(6) 	op: load left
240:    SUB  0,1,0 	op !=
241:    JNE  0,2(7) 	br if true
242:    LDC  0,0(0) 	false case
243:    LDA  7,1(7) 	unconditional jmp
244:    LDC  0,1(0) 	true case
* <- Op
* while: jump to end belongs here
* -> switch
* -> Id
246:     LD  0,0(5) 	load id value
* <- Id
247:     ST  0,0(6) 	switch: save value
* switch: case
* -> Const
248:    LDC  0,1(0) 	load const
* <- Const
249:     LD  1,0(6) 	switch: load value
250:    SUB  0,1,0 	switch: compare
* -> ++
252:     LD  0,1(5) 	load id value
253:    LDC  1,1(0) 	load const 1
254:    ADD  0,0,1 	op ++
255:     ST  0,1(5) 	++: store value
* <- ++
251:    JNE  0,5(7) 	switch: jmp to next case
* switch: case
* -> Const
257:    LDC  0,2(0) 	load const
* <- Const
258:     LD  1,0(6) 	switch: load value
259:    SUB  0,1,0 	switch: compare
* -> ++
261:     LD  0,2(5) 	load id value
262:    LDC  1,1(0) 	load const 1
263:    ADD  0,0,1 	op ++
264:     ST  0,2(5) 	++: store value
* <- ++
260:    JNE  0,5(7) 	switch: jmp to next case
* switch: case
* -> Const
266:    LDC  0,3(0) 	load const
* <- Const
267:     LD  1,0(6) 	switch: load value
268:    SUB  0,1,0 	switch: compare
* -> ++
270:     LD  0,3(5) 	load id value
271:    LDC  1,1(0) 	load const 1
272:    ADD  0,0,1 	op ++
273:     ST  0,3(5) 	++: store value
* <- ++
269:    JNE  0,5(7) 	switch: jmp to next case
* switch: case
* -> Const
275:    LDC  0,4(0) 	load const
* <- Const
276:     LD  1,0(6) 	switch: load value
277:    SUB  0,1,0 	switch: compare
* -> ++
279:     LD  0,4(5) 	load id value
280:    LDC  1,1(0) 	load const 1
281:    ADD  0,0,1 	op ++
282:     ST  0,4(5) 	++: store value
* <- ++
278:    JNE  0,5(7) 	switch: jmp to next case
256:    LDA  7,27(7) 	switch: jmp to end
265:    LDA  7,18(7) 	switch: jmp to end
274:    LDA  7,9(7) 	switch: jmp to end
283:    LDA  7,0(7) 	switch: jmp to end
* <- switch
* -> write string "Voto: "
284:    LDC  0,86(0) 	load char "V"
285:   OUTC  0,0,0 	write char
286:    LDC  0,111(0) 	load char "o"
287:   OUTC  0,0,0 	write char
288:    LDC  0,116(0) 	load char "t"
289:   OUTC  0,0,0 	write char
290:    LDC  0,111(0) 	load char "o"
291:   OUTC  0,0,0 	write char
292:    LDC  0,58(0) 	load char ":"
293:   OUTC  0,0,0 	write char
294:    LDC  0,32(0) 	load char " "
295:   OUTC  0,0,0 	write char
* <- write string
296:     IN  0,0,0 	read integer value
297:     ST  0,0(5) 	read: store value
298:    LDA  7,-63(7) 	while: jmp back to test
245:    JEQ  0,53(7) 	while: jmp to end
* <- while
* -> assign
* -> Op
* -> Op
* -> Op
* -> Id
299:     LD  0,1(5) 	load id value
* <- Id
300:     ST  0,0(6) 	op: push left
* -> Id
301:     LD  0,2(5) 	load id value
* <- Id
302:     LD  1,0(6) 	op: load left
303:    ADD  0,1,0 	op +
* <- Op
304:     ST  0,0(6) 	op: push left
* -> Id
305:     LD  0,3(5) 	load id value
* <- Id
306:     LD  1,0(6) 	op: load left
307:    ADD  0,1,0 	op +
* <- Op
308:     ST  0,0(6) 	op: push left
* -> Id
309:     LD  0,4(5) 	load id value
* <- Id
310:     LD  1,0(6) 	op: load left
311:    ADD  0,1,0 	op +
* <- Op
312:     ST  0,5(5) 	assign: store value
* <- assign
* -> write string "Total de votos: "
313:    LDC  0,84(0) 	load char "T"
314:   OUTC  0,0,0 	write char
315:    LDC  0,111(0) 	load char "o"
316:   OUTC  0,0,0 	write char
317:    LDC  0,116(0) 	load char "t"
318:   OUTC  0,0,0 	write char
319:    LDC  0,97(0) 	load char "a"
320:   OUTC  0,0,0 	write char
321:    LDC  0,108(0) 	load char "l"
322:   OUTC  0,0,0 	write char
323:    LDC  0,32(0) 	load char " "
324:   OUTC  0,0,0 	write char
325:    LDC  0,100(0) 	load char "d"
326:   OUTC  0,0,0 	write char
327:    LDC  0,101(0) 	load char "e"
328:   OUTC  0,0,0 	write char
329:    LDC  0,32(0) 	load char " "
330:   OUTC  0,0,0 	write char
331:    LDC  0,118(0) 	load char "v"
332:   OUTC  0,0,0 	write char
333:    LDC  0,111(0) 	load char "o"
334:   OUTC  0,0,0 	write char
335:    LDC  0,116(0) 	load char "t"
336:   OUTC  0,0,0 	write char
337:    LDC  0,111(0) 	load char "o"
338:   OUTC  0,0,0 	write char
339:    LDC  0,115(0) 	load char "s"
340:   OUTC  0,0,0 	write char
341:    LDC  0,58(0) 	load char ":"
342:   OUTC  0,0,0 	write char
343:    LDC  0,32(0) 	load char " "
344:   OUTC  0,0,0 	write char
* <- write string
* -> Id
345:     LD  0,5(5) 	load id value
* <- Id
346:    OUT  0,0,0 	write ac
* -> write string "Candidato 1 - votos: "
347:    LDC  0,67(0) 	load char "C"
348:   OUTC  0,0,0 	write char
349:    LDC  0,97(0) 	load char "a"
350:   OUTC  0,0,0 	write char
351:    LDC  0,110(0) 	load char "n"
352:   OUTC  0,0,0 	write char
353:    LDC  0,100(0) 	load char "d"
354:   OUTC  0,0,0 	write char
355:    LDC  0,105(0) 	load char "i"
356:   OUTC  0,0,0 	write char
357:    LDC  0,100(0) 	load char "d"
358:   OUTC  0,0,0 	write char
359:    LDC  0,97(0) 	load char "a"
360:   OUTC  0,0,0 	write char
361:    LDC  0,116(0) 	load char "t"
362:   OUTC  0,0,0 	write char
363:    LDC  0,111(0) 	load char "o"
364:   OUTC  0,0,0 	write char
365:    LDC  0,32(0) 	load char " "
366:   OUTC  0,0,0 	write char
367:    LDC  0,49(0) 	load char "1"
368:   OUTC  0,0,0 	write char
369:    LDC  0,32(0) 	load char " "
370:   OUTC  0,0,0 	write char
371:    LDC  0,45(0) 	load char "-"
372:   OUTC  0,0,0 	write char
373:    LDC  0,32(0) 	load char " "
374:   OUTC  0,0,0 	write char
375:    LDC  0,118(0) 	load char "v"
376:   OUTC  0,0,0 	write char
377:    LDC  0,111(0) 	load char "o"
378:   OUTC  0,0,0 	write char
379:    LDC  0,116(0) 	load char "t"
380:   OUTC  0,0,0 	write char
381:    LDC  0,111(0) 	load char "o"
382:   OUTC  0,0,0 	write char
383:    LDC  0,115(0) 	load char "s"
384:   OUTC  0,0,0 	write char
385:    LDC  0,58(0) 	load char ":"
386:   OUTC  0,0,0 	write char
387:    LDC  0,32(0) 	load char " "
388:   OUTC  0,0,0 	write char
* <- write string
* -> Id
389:     LD  0,1(5) 	load id value
* <- Id
390:    OUT  0,0,0 	write ac
* -> assign
* -> Op
* -> Op
* -> Id
391:     LD  0,1(5) 	load id value
392:    LDC  1,0.0(0) 	int -> float: load 0.0
393:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
394:     ST  0,0(6) 	op: push left
* -> Const
395:    LDC  0,100.0(0) 	load const
* <- Const
396:     LD  1,0(6) 	op: load left
397:    MUL  0,1,0 	op *
* <- Op
398:     ST  0,0(6) 	op: push left
* -> Id
399:     LD  0,5(5) 	load id value
400:    LDC  1,0.0(0) 	int -> float: load 0.0
401:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
402:     LD  1,0(6) 	op: load left
403:    DIV  0,1,0 	op /
* <- Op
404:     ST  0,6(5) 	assign: store value
* <- assign
* -> write string "Candidato 1 - porcentaje: "
405:    LDC  0,67(0) 	load char "C"
406:   OUTC  0,0,0 	write char
407:    LDC  0,97(0) 	load char "a"
408:   OUTC  0,0,0 	write char
409:    LDC  0,110(0) 	load char "n"
410:   OUTC  0,0,0 	write char
411:    LDC  0,100(0) 	load char "d"
412:   OUTC  0,0,0 	write char
413:    LDC  0,105(0) 	load char "i"
414:   OUTC  0,0,0 	write char
415:    LDC  0,100(0) 	load char "d"
416:   OUTC  0,0,0 	write char
417:    LDC  0,97(0) 	load char "a"
418:   OUTC  0,0,0 	write char
419:    LDC  0,116(0) 	load char "t"
420:   OUTC  0,0,0 	write char
421:    LDC  0,111(0) 	load char "o"
422:   OUTC  0,0,0 	write char
423:    LDC  0,32(0) 	load char " "
424:   OUTC  0,0,0 	write char
425:    LDC  0,49(0) 	load char "1"
426:   OUTC  0,0,0 	write char
427:    LDC  0,32(0) 	load char " "
428:   OUTC  0,0,0 	write char
429:    LDC  0,45(0) 	load char "-"
430:   OUTC  0,0,0 	write char
431:    LDC  0,32(0) 	load char " "
432:   OUTC  0,0,0 	write char
433:    LDC  0,112(0) 	load char "p"
434:   OUTC  0,0,0 	write char
435:    LDC  0,111(0) 	load char "o"
436:   OUTC  0,0,0 	write char
437:    LDC  0,114(0) 	load char "r"
438:   OUTC  0,0,0 	write char
439:    LDC  0,99(0) 	load char "c"
440:   OUTC  0,0,0 	write char
441:    LDC  0,101(0) 	load char "e"
442:   OUTC  0,0,0 	write char
443:    LDC  0,110(0) 	load char "n"
444:   OUTC  0,0,0 	write char
445:    LDC  0,116(0) 	load char "t"
446:   OUTC  0,0,0 	write char
447:    LDC  0,97(0) 	load char "a"
448:   OUTC  0,0,0 	write char
449:    LDC  0,106(0) 	load char "j"
450:   OUTC  0,0,0 	write char
451:    LDC  0,101(0) 	load char "e"
452:   OUTC  0,0,0 	write char
453:    LDC  0,58(0) 	load char ":"
454:   OUTC  0,0,0 	write char
455:    LDC  0,32(0) 	load char " "
456:   OUTC  0,0,0 	write char
* <- write string
* -> Id
457:     LD  0,6(5) 	load id value
* <- Id
458:    OUT  0,0,0 	write ac
* -> write string "Candidato 2 - votos: "
459:    LDC  0,67(0) 	load char "C"
460:   OUTC  0,0,0 	write char
461:    LDC  0,97(0) 	load char "a"
462:   OUTC  0,0,0 	write char
463:    LDC  0,110(0) 	load char "n"
464:   OUTC  0,0,0 	write char
465:    LDC  0,100(0) 	load char "d"
466:   OUTC  0,0,0 	write char
467:    LDC  0,105(0) 	load char "i"
468:   OUTC  0,0,0 	write char
469:    LDC  0,100(0) 	load char "d"
470:   OUTC  0,0,0 	write char
471:    LDC  0,97(0) 	load char "a"
472:   OUTC  0,0,0 	write char
473:    LDC  0,116(0) 	load char "t"
474:   OUTC  0,0,0 	write char
475:    LDC  0,111(0) 	load char "o"
476:   OUTC  0,0,0 	write char
477:    LDC  0,32(0) 	load char " "
478:   OUTC  0,0,0 	write char
479:    LDC  0,50(0) 	load char "2"
480:   OUTC  0,0,0 	write char
481:    LDC  0,32(0) 	load char " "
482:   OUTC  0,0,0 	write char
483:    LDC  0,45(0) 	load char "-"
484:   OUTC  0,0,0 	write char
485:    LDC  0,32(0) 	load char " "
486:   OUTC  0,0,0 	write char
487:    LDC  0,118(0) 	load char "v"
488:   OUTC  0,0,0 	write char
489:    LDC  0,111(0) 	load char "o"
490:   OUTC  0,0,0 	write char
491:    LDC  0,116(0) 	load char "t"
492:   OUTC  0,0,0 	write char
493:    LDC  0,111(0) 	load char "o"
494:   OUTC  0,0,0 	write char
495:    LDC  0,115(0) 	load char "s"
496:   OUTC  0,0,0 	write char
497:    LDC  0,58(0) 	load char ":"
498:   OUTC  0,0,0 	write char
499:    LDC  0,32(0) 	load char " "
500:   OUTC  0,0,0 	write char
* <- write string
* -> Id
501:     LD  0,2(5) 	load id value
* <- Id
502:    OUT  0,0,0 	write ac
* -> assign
* -> Op
* -> Op
* -> Id
503:     LD  0,2(5) 	load id value
504:    LDC  1,0.0(0) 	int -> float: load 0.0
505:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
506:     ST  0,0(6) 	op: push left
* -> Const
507:    LDC  0,100.0(0) 	load const
* <- Const
508:     LD  1,0(6) 	op: load left
509:    MUL  0,1,0 	op *
* <- Op
510:     ST  0,0(6) 	op: push left
* -> Id
511:     LD  0,5(5) 	load id value
512:    LDC  1,0.0(0) 	int -> float: load 0.0
513:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
514:     LD  1,0(6) 	op: load left
515:    DIV  0,1,0 	op /
* <- Op
516:     ST  0,6(5) 	assign: store value
* <- assign
* -> write string "Candidato 2 - porcentaje: "
517:    LDC  0,67(0) 	load char "C"
518:   OUTC  0,0,0 	write char
519:    LDC  0,97(0) 	load char "a"
520:   OUTC  0,0,0 	write char
521:    LDC  0,110(0) 	load char "n"
522:   OUTC  0,0,0 	write char
523:    LDC  0,100(0) 	load char "d"
524:   OUTC  0,0,0 	write char
525:    LDC  0,105(0) 	load char "i"
526:   OUTC  0,0,0 	write char
527:    LDC  0,100(0) 	load char "d"
528:   OUTC  0,0,0 	write char
529:    LDC  0,97(0) 	load char "a"
530:   OUTC  0,0,0 	write char
531:    LDC  0,116(0) 	load char "t"
532:   OUTC  0,0,0 	write char
533:    LDC  0,111(0) 	load char "o"
534:   OUTC  0,0,0 	write char
535:    LDC  0,32(0) 	load char " "
536:   OUTC  0,0,0 	write char
537:    LDC  0,50(0) 	load char "2"
538:   OUTC  0,0,0 	write char
539:    LDC  0,32(0) 	load char " "
540:   OUTC  0,0,0 	write char
541:    LDC  0,45(0) 	load char "-"
542:   OUTC  0,0,0 	write char
543:    LDC  0,32(0) 	load char " "
544:   OUTC  0,0,0 	write char
545:    LDC  0,112(0) 	load char "p"
546:   OUTC  0,0,0 	write char
547:    LDC  0,111(0) 	load char "o"
548:   OUTC  0,0,0 	write char
549:    LDC  0,114(0) 	load char "r"
550:   OUTC  0,0,0 	write char
551:    LDC  0,99(0) 	load char "c"
552:   OUTC  0,0,0 	write char
553:    LDC  0,101(0) 	load char "e"
554:   OUTC  0,0,0 	write char
555:    LDC  0,110(0) 	load char "n"
556:   OUTC  0,0,0 	write char
557:    LDC  0,116(0) 	load char "t"
558:   OUTC  0,0,0 	write char
559:    LDC  0,97(0) 	load char "a"
560:   OUTC  0,0,0 	write char
561:    LDC  0,106(0) 	load char "j"
562:   OUTC  0,0,0 	write char
563:    LDC  0,101(0) 	load char "e"
564:   OUTC  0,0,0 	write char
565:    LDC  0,58(0) 	load char ":"
566:   OUTC  0,0,0 	write char
567:    LDC  0,32(0) 	load char " "
568:   OUTC  0,0,0 	write char
* <- write string
* -> Id
569:     LD  0,6(5) 	load id value
* <- Id
570:    OUT  0,0,0 	write ac
* -> write string "Candidato 3 - votos: "
571:    LDC  0,67(0) 	load char "C"
572:   OUTC  0,0,0 	write char
573:    LDC  0,97(0) 	load char "a"
574:   OUTC  0,0,0 	write char
575:    LDC  0,110(0) 	load char "n"
576:   OUTC  0,0,0 	write char
577:    LDC  0,100(0) 	load char "d"
578:   OUTC  0,0,0 	write char
579:    LDC  0,105(0) 	load char "i"
580:   OUTC  0,0,0 	write char
581:    LDC  0,100(0) 	load char "d"
582:   OUTC  0,0,0 	write char
583:    LDC  0,97(0) 	load char "a"
584:   OUTC  0,0,0 	write char
585:    LDC  0,116(0) 	load char "t"
586:   OUTC  0,0,0 	write char
587:    LDC  0,111(0) 	load char "o"
588:   OUTC  0,0,0 	write char
589:    LDC  0,32(0) 	load char " "
590:   OUTC  0,0,0 	write char
591:    LDC  0,51(0) 	load char "3"
592:   OUTC  0,0,0 	write char
593:    LDC  0,32(0) 	load char " "
594:   OUTC  0,0,0 	write char
595:    LDC  0,45(0) 	load char "-"
596:   OUTC  0,0,0 	write char
597:    LDC  0,32(0) 	load char " "
598:   OUTC  0,0,0 	write char
599:    LDC  0,118(0) 	load char "v"
600:   OUTC  0,0,0 	write char
601:    LDC  0,111(0) 	load char "o"
602:   OUTC  0,0,0 	write char
603:    LDC  0,116(0) 	load char "t"
604:   OUTC  0,0,0 	write char
605:    LDC  0,111(0) 	load char "o"
606:   OUTC  0,0,0 	write char
607:    LDC  0,115(0) 	load char "s"
608:   OUTC  0,0,0 	write char
609:    LDC  0,58(0) 	load char ":"
610:   OUTC  0,0,0 	write char
611:    LDC  0,32(0) 	load char " "
612:   OUTC  0,0,0 	write char
* <- write string
* -> Id
613:     LD  0,3(5) 	load id value
* <- Id
614:    OUT  0,0,0 	write ac
* -> assign
* -> Op
* -> Op
* -> Id
615:     LD  0,3(5) 	load id value
616:    LDC  1,0.0(0) 	int -> float: load 0.0
617:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
618:     ST  0,0(6) 	op: push left
* -> Const
619:    LDC  0,100.0(0) 	load const
* <- Const
620:     LD  1,0(6) 	op: load left
621:    MUL  0,1,0 	op *
* <- Op
622:     ST  0,0(6) 	op: push left
* -> Id
623:     LD  0,5(5) 	load id value
624:    LDC  1,0.0(0) 	int -> float: load 0.0
625:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
626:     LD  1,0(6) 	op: load left
627:    DIV  0,1,0 	op /
* <- Op
628:     ST  0,6(5) 	assign: store value
* <- assign
* -> write string "Candidato 3 - porcentaje: "
629:    LDC  0,67(0) 	load char "C"
630:   OUTC  0,0,0 	write char
631:    LDC  0,97(0) 	load char "a"
632:   OUTC  0,0,0 	write char
633:    LDC  0,110(0) 	load char "n"
634:   OUTC  0,0,0 	write char
635:    LDC  0,100(0) 	load char "d"
636:   OUTC  0,0,0 	write char
637:    LDC  0,105(0) 	load char "i"
638:   OUTC  0,0,0 	write char
639:    LDC  0,100(0) 	load char "d"
640:   OUTC  0,0,0 	write char
641:    LDC  0,97(0) 	load char "a"
642:   OUTC  0,0,0 	write char
643:    LDC  0,116(0) 	load char "t"
644:   OUTC  0,0,0 	write char
645:    LDC  0,111(0) 	load char "o"
646:   OUTC  0,0,0 	write char
647:    LDC  0,32(0) 	load char " "
648:   OUTC  0,0,0 	write char
649:    LDC  0,51(0) 	load char "3"
650:   OUTC  0,0,0 	write char
651:    LDC  0,32(0) 	load char " "
652:   OUTC  0,0,0 	write char
653:    LDC  0,45(0) 	load char "-"
654:   OUTC  0,0,0 	write char
655:    LDC  0,32(0) 	load char " "
656:   OUTC  0,0,0 	write char
657:    LDC  0,112(0) 	load char "p"
658:   OUTC  0,0,0 	write char
659:    LDC  0,111(0) 	load char "o"
660:   OUTC  0,0,0 	write char
661:    LDC  0,114(0) 	load char "r"
662:   OUTC  0,0,0 	write char
663:    LDC  0,99(0) 	load char "c"
664:   OUTC  0,0,0 	write char
665:    LDC  0,101(0) 	load char "e"
666:   OUTC  0,0,0 	write char
667:    LDC  0,110(0) 	load char "n"
668:   OUTC  0,0,0 	write char
669:    LDC  0,116(0) 	load char "t"
670:   OUTC  0,0,0 	write char
671:    LDC  0,97(0) 	load char "a"
672:   OUTC  0,0,0 	write char
673:    LDC  0,106(0) 	load char "j"
674:   OUTC  0,0,0 	write char
675:    LDC  0,101(0) 	load char "e"
676:   OUTC  0,0,0 	write char
677:    LDC  0,58(0) 	load char ":"
678:   OUTC  0,0,0 	write char
679:    LDC  0,32(0) 	load char " "
680:   OUTC  0,0,0 	write char
* <- write string
* -> Id
681:     LD  0,6(5) 	load id value
* <- Id
682:    OUT  0,0,0 	write ac
* -> write string "Candidato 4 - votos: "
683:    LDC  0,67(0) 	load char "C"
684:   OUTC  0,0,0 	write char
685:    LDC  0,97(0) 	load char "a"
686:   OUTC  0,0,0 	write char
687:    LDC  0,110(0) 	load char "n"
688:   OUTC  0,0,0 	write char
689:    LDC  0,100(0) 	load char "d"
690:   OUTC  0,0,0 	write char
691:    LDC  0,105(0) 	load char "i"
692:   OUTC  0,0,0 	write char
693:    LDC  0,100(0) 	load char "d"
694:   OUTC  0,0,0 	write char
695:    LDC  0,97(0) 	load char "a"
696:   OUTC  0,0,0 	write char
697:    LDC  0,116(0) 	load char "t"
698:   OUTC  0,0,0 	write char
699:    LDC  0,111(0) 	load char "o"
700:   OUTC  0,0,0 	write char
701:    LDC  0,32(0) 	load char " "
702:   OUTC  0,0,0 	write char
703:    LDC  0,52(0) 	load char "4"
704:   OUTC  0,0,0 	write char
705:    LDC  0,32(0) 	load char " "
706:   OUTC  0,0,0 	write char
707:    LDC  0,45(0) 	load char "-"
708:   OUTC  0,0,0 	write char
709:    LDC  0,32(0) 	load char " "
710:   OUTC  0,0,0 	write char
711:    LDC  0,118(0) 	load char "v"
712:   OUTC  0,0,0 	write char
713:    LDC  0,111(0) 	load char "o"
714:   OUTC  0,0,0 	write char
715:    LDC  0,116(0) 	load char "t"
716:   OUTC  0,0,0 	write char
717:    LDC  0,111(0) 	load char "o"
718:   OUTC  0,0,0 	write char
719:    LDC  0,115(0) 	load char "s"
720:   OUTC  0,0,0 	write char
721:    LDC  0,58(0) 	load char ":"
722:   OUTC  0,0,0 	write char
723:    LDC  0,32(0) 	load char " "
724:   OUTC  0,0,0 	write char
* <- write string
* -> Id
725:     LD  0,4(5) 	load id value
* <- Id
726:    OUT  0,0,0 	write ac
* -> assign
* -> Op
* -> Op
* -> Id
727:     LD  0,4(5) 	load id value
728:    LDC  1,0.0(0) 	int -> float: load 0.0
729:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
730:     ST  0,0(6) 	op: push left
* -> Const
731:    LDC  0,100.0(0) 	load const
* <- Const
732:     LD  1,0(6) 	op: load left
733:    MUL  0,1,0 	op *
* <- Op
734:     ST  0,0(6) 	op: push left
* -> Id
735:     LD  0,5(5) 	load id value
736:    LDC  1,0.0(0) 	int -> float: load 0.0
737:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Id
738:     LD  1,0(6) 	op: load left
739:    DIV  0,1,0 	op /
* <- Op
740:     ST  0,6(5) 	assign: store value
* <- assign
* -> write string "Candidato 4 - porcentaje: "
741:    LDC  0,67(0) 	load char "C"
742:   OUTC  0,0,0 	write char
743:    LDC  0,97(0) 	load char "a"
744:   OUTC  0,0,0 	write char
745:    LDC  0,110(0) 	load char "n"
746:   OUTC  0,0,0 	write char
747:    LDC  0,100(0) 	load char "d"
748:   OUTC  0,0,0 	write char
749:    LDC  0,105(0) 	load char "i"
750:   OUTC  0,0,0 	write char
751:    LDC  0,100(0) 	load char "d"
752:   OUTC  0,0,0 	write char
753:    LDC  0,97(0) 	load char "a"
754:   OUTC  0,0,0 	write char
755:    LDC  0,116(0) 	load char "t"
756:   OUTC  0,0,0 	write char
757:    LDC  0,111(0) 	load char "o"
758:   OUTC  0,0,0 	write char
759:    LDC  0,32(0) 	load char " "
760:   OUTC  0,0,0 	write char
761:    LDC  0,52(0) 	load char "4"
762:   OUTC  0,0,0 	write char
763:    LDC  0,32(0) 	load char " "
764:   OUTC  0,0,0 	write char
765:    LDC  0,45(0) 	load char "-"
766:   OUTC  0,0,0 	write char
767:    LDC  0,32(0) 	load char " "
768:   OUTC  0,0,0 	write char
769:    LDC  0,112(0) 	load char "p"
770:   OUTC  0,0,0 	write char
771:    LDC  0,111(0) 	load char "o"
772:   OUTC  0,0,0 	write char
773:    LDC  0,114(0) 	load char "r"
774:   OUTC  0,0,0 	write char
775:    LDC  0,99(0) 	load char "c"
776:   OUTC  0,0,0 	write char
777:    LDC  0,101(0) 	load char "e"
778:   OUTC  0,0,0 	write char
779:    LDC  0,110(0) 	load char "n"
780:   OUTC  0,0,0 	write char
781:    LDC  0,116(0) 	load char "t"
782:   OUTC  0,0,0 	write char
783:    LDC  0,97(0) 	load char "a"
784:   OUTC  0,0,0 	write char
785:    LDC  0,106(0) 	load char "j"
786:   OUTC  0,0,0 	write char
787:    LDC  0,101(0) 	load char "e"
788:   OUTC  0,0,0 	write char
789:    LDC  0,58(0) 	load char ":"
790:   OUTC  0,0,0 	write char
791:    LDC  0,32(0) 	load char " "
792:   OUTC  0,0,0 	write char
* <- write string
* -> Id
793:     LD  0,6(5) 	load id value
* <- Id
794:    OUT  0,0,0 	write ac
* End of execution.
795:   HALT  0,0,0 	
