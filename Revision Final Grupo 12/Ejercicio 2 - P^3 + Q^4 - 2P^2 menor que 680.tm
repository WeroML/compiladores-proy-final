* Compilacion a codigo TM
* File: Ejercicio 2 - P^3 + Q^4 - 2P^2 menor que 680.tm
* Standard prelude:
  0:     LD  6,0(0) 	load maxaddress from location 0
  1:     ST  0,0(0) 	clear location 0
* End of standard prelude.
* declaracion int: p -> 0(5)
* declaracion int: q -> 1(5)
* -> write string "=== Ejercicio 2: P^3 + Q^4 - 2*P^2 < 680 ===\n"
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
 30:    LDC  0,50(0) 	load char "2"
 31:   OUTC  0,0,0 	write char
 32:    LDC  0,58(0) 	load char ":"
 33:   OUTC  0,0,0 	write char
 34:    LDC  0,32(0) 	load char " "
 35:   OUTC  0,0,0 	write char
 36:    LDC  0,80(0) 	load char "P"
 37:   OUTC  0,0,0 	write char
 38:    LDC  0,94(0) 	load char "^"
 39:   OUTC  0,0,0 	write char
 40:    LDC  0,51(0) 	load char "3"
 41:   OUTC  0,0,0 	write char
 42:    LDC  0,32(0) 	load char " "
 43:   OUTC  0,0,0 	write char
 44:    LDC  0,43(0) 	load char "+"
 45:   OUTC  0,0,0 	write char
 46:    LDC  0,32(0) 	load char " "
 47:   OUTC  0,0,0 	write char
 48:    LDC  0,81(0) 	load char "Q"
 49:   OUTC  0,0,0 	write char
 50:    LDC  0,94(0) 	load char "^"
 51:   OUTC  0,0,0 	write char
 52:    LDC  0,52(0) 	load char "4"
 53:   OUTC  0,0,0 	write char
 54:    LDC  0,32(0) 	load char " "
 55:   OUTC  0,0,0 	write char
 56:    LDC  0,45(0) 	load char "-"
 57:   OUTC  0,0,0 	write char
 58:    LDC  0,32(0) 	load char " "
 59:   OUTC  0,0,0 	write char
 60:    LDC  0,50(0) 	load char "2"
 61:   OUTC  0,0,0 	write char
 62:    LDC  0,42(0) 	load char "*"
 63:   OUTC  0,0,0 	write char
 64:    LDC  0,80(0) 	load char "P"
 65:   OUTC  0,0,0 	write char
 66:    LDC  0,94(0) 	load char "^"
 67:   OUTC  0,0,0 	write char
 68:    LDC  0,50(0) 	load char "2"
 69:   OUTC  0,0,0 	write char
 70:    LDC  0,32(0) 	load char " "
 71:   OUTC  0,0,0 	write char
 72:    LDC  0,60(0) 	load char "<"
 73:   OUTC  0,0,0 	write char
 74:    LDC  0,32(0) 	load char " "
 75:   OUTC  0,0,0 	write char
 76:    LDC  0,54(0) 	load char "6"
 77:   OUTC  0,0,0 	write char
 78:    LDC  0,56(0) 	load char "8"
 79:   OUTC  0,0,0 	write char
 80:    LDC  0,48(0) 	load char "0"
 81:   OUTC  0,0,0 	write char
 82:    LDC  0,32(0) 	load char " "
 83:   OUTC  0,0,0 	write char
 84:    LDC  0,61(0) 	load char "="
 85:   OUTC  0,0,0 	write char
 86:    LDC  0,61(0) 	load char "="
 87:   OUTC  0,0,0 	write char
 88:    LDC  0,61(0) 	load char "="
 89:   OUTC  0,0,0 	write char
 90:    LDC  0,10(0) 	load char "\n"
 91:   OUTC  0,0,0 	write char
* <- write string
* -> write string "Ingrese P: "
 92:    LDC  0,73(0) 	load char "I"
 93:   OUTC  0,0,0 	write char
 94:    LDC  0,110(0) 	load char "n"
 95:   OUTC  0,0,0 	write char
 96:    LDC  0,103(0) 	load char "g"
 97:   OUTC  0,0,0 	write char
 98:    LDC  0,114(0) 	load char "r"
 99:   OUTC  0,0,0 	write char
100:    LDC  0,101(0) 	load char "e"
101:   OUTC  0,0,0 	write char
102:    LDC  0,115(0) 	load char "s"
103:   OUTC  0,0,0 	write char
104:    LDC  0,101(0) 	load char "e"
105:   OUTC  0,0,0 	write char
106:    LDC  0,32(0) 	load char " "
107:   OUTC  0,0,0 	write char
108:    LDC  0,80(0) 	load char "P"
109:   OUTC  0,0,0 	write char
110:    LDC  0,58(0) 	load char ":"
111:   OUTC  0,0,0 	write char
112:    LDC  0,32(0) 	load char " "
113:   OUTC  0,0,0 	write char
* <- write string
114:     IN  0,0,0 	read integer value
115:     ST  0,0(5) 	read: store value
* -> write string "Ingrese Q: "
116:    LDC  0,73(0) 	load char "I"
117:   OUTC  0,0,0 	write char
118:    LDC  0,110(0) 	load char "n"
119:   OUTC  0,0,0 	write char
120:    LDC  0,103(0) 	load char "g"
121:   OUTC  0,0,0 	write char
122:    LDC  0,114(0) 	load char "r"
123:   OUTC  0,0,0 	write char
124:    LDC  0,101(0) 	load char "e"
125:   OUTC  0,0,0 	write char
126:    LDC  0,115(0) 	load char "s"
127:   OUTC  0,0,0 	write char
128:    LDC  0,101(0) 	load char "e"
129:   OUTC  0,0,0 	write char
130:    LDC  0,32(0) 	load char " "
131:   OUTC  0,0,0 	write char
132:    LDC  0,81(0) 	load char "Q"
133:   OUTC  0,0,0 	write char
134:    LDC  0,58(0) 	load char ":"
135:   OUTC  0,0,0 	write char
136:    LDC  0,32(0) 	load char " "
137:   OUTC  0,0,0 	write char
* <- write string
138:     IN  0,0,0 	read integer value
139:     ST  0,1(5) 	read: store value
* -> if
* -> Op
* -> Op
* -> Op
* -> Op
* -> Id
140:     LD  0,0(5) 	load id value
* <- Id
141:     ST  0,0(6) 	op ^: save base
* -> Const
142:    LDC  0,3(0) 	load const
* <- Const
143:     ST  0,-1(6) 	op ^: save exponent
144:    LDC  0,1(0) 	op ^: result = 1
145:     ST  0,-2(6) 	op ^: save result
146:    LDC  0,0(0) 	op ^: negative = 0
147:     ST  0,-3(6) 	op ^: save negative flag
148:     LD  0,-1(6) 	op ^: load exponent
150:    LDC  1,0(0) 	op ^: load 0
151:    SUB  0,1,0 	op ^: exponent = -exponent
152:     ST  0,-1(6) 	op ^: store exponent
153:    LDC  0,1(0) 	op ^: negative = 1
154:     ST  0,-3(6) 	op ^: store negative flag
149:    JGE  0,5(7) 	op ^: skip if exponent >= 0
* op ^: loop comes back here
155:     LD  0,-1(6) 	op ^: load exponent
157:     LD  0,-2(6) 	op ^: load result
158:     LD  1,0(6) 	op ^: load base
159:    MUL  0,0,1 	op ^: result = result * base
160:     ST  0,-2(6) 	op ^: store result
161:     LD  0,-1(6) 	op ^: load exponent
162:    LDC  1,1(0) 	op ^: load const 1
163:    SUB  0,0,1 	op ^: exponent = exponent - 1
164:     ST  0,-1(6) 	op ^: store exponent
165:    LDA  7,-11(7) 	op ^: jmp back to loop
156:    JLE  0,9(7) 	op ^: exit loop if exponent <= 0
166:     LD  0,-3(6) 	op ^: load negative flag
168:    LDC  1,1(0) 	op ^: load 1
169:     LD  0,-2(6) 	op ^: load result
170:    DIV  0,1,0 	op ^: result = 1 / result
171:     ST  0,-2(6) 	op ^: store result
167:    JEQ  0,4(7) 	op ^: skip if exponent was >= 0
172:     LD  0,-2(6) 	op ^: load result
* <- Op
173:     ST  0,0(6) 	op: push left
* -> Op
* -> Id
174:     LD  0,1(5) 	load id value
* <- Id
175:     ST  0,-1(6) 	op ^: save base
* -> Const
176:    LDC  0,4(0) 	load const
* <- Const
177:     ST  0,-2(6) 	op ^: save exponent
178:    LDC  0,1(0) 	op ^: result = 1
179:     ST  0,-3(6) 	op ^: save result
180:    LDC  0,0(0) 	op ^: negative = 0
181:     ST  0,-4(6) 	op ^: save negative flag
182:     LD  0,-2(6) 	op ^: load exponent
184:    LDC  1,0(0) 	op ^: load 0
185:    SUB  0,1,0 	op ^: exponent = -exponent
186:     ST  0,-2(6) 	op ^: store exponent
187:    LDC  0,1(0) 	op ^: negative = 1
188:     ST  0,-4(6) 	op ^: store negative flag
183:    JGE  0,5(7) 	op ^: skip if exponent >= 0
* op ^: loop comes back here
189:     LD  0,-2(6) 	op ^: load exponent
191:     LD  0,-3(6) 	op ^: load result
192:     LD  1,-1(6) 	op ^: load base
193:    MUL  0,0,1 	op ^: result = result * base
194:     ST  0,-3(6) 	op ^: store result
195:     LD  0,-2(6) 	op ^: load exponent
196:    LDC  1,1(0) 	op ^: load const 1
197:    SUB  0,0,1 	op ^: exponent = exponent - 1
198:     ST  0,-2(6) 	op ^: store exponent
199:    LDA  7,-11(7) 	op ^: jmp back to loop
190:    JLE  0,9(7) 	op ^: exit loop if exponent <= 0
200:     LD  0,-4(6) 	op ^: load negative flag
202:    LDC  1,1(0) 	op ^: load 1
203:     LD  0,-3(6) 	op ^: load result
204:    DIV  0,1,0 	op ^: result = 1 / result
205:     ST  0,-3(6) 	op ^: store result
201:    JEQ  0,4(7) 	op ^: skip if exponent was >= 0
206:     LD  0,-3(6) 	op ^: load result
* <- Op
207:     LD  1,0(6) 	op: load left
208:    ADD  0,1,0 	op +
* <- Op
209:     ST  0,0(6) 	op: push left
* -> Op
* -> Const
210:    LDC  0,2(0) 	load const
* <- Const
211:     ST  0,-1(6) 	op: push left
* -> Op
* -> Id
212:     LD  0,0(5) 	load id value
* <- Id
213:     ST  0,-2(6) 	op ^: save base
* -> Const
214:    LDC  0,2(0) 	load const
* <- Const
215:     ST  0,-3(6) 	op ^: save exponent
216:    LDC  0,1(0) 	op ^: result = 1
217:     ST  0,-4(6) 	op ^: save result
218:    LDC  0,0(0) 	op ^: negative = 0
219:     ST  0,-5(6) 	op ^: save negative flag
220:     LD  0,-3(6) 	op ^: load exponent
222:    LDC  1,0(0) 	op ^: load 0
223:    SUB  0,1,0 	op ^: exponent = -exponent
224:     ST  0,-3(6) 	op ^: store exponent
225:    LDC  0,1(0) 	op ^: negative = 1
226:     ST  0,-5(6) 	op ^: store negative flag
221:    JGE  0,5(7) 	op ^: skip if exponent >= 0
* op ^: loop comes back here
227:     LD  0,-3(6) 	op ^: load exponent
229:     LD  0,-4(6) 	op ^: load result
230:     LD  1,-2(6) 	op ^: load base
231:    MUL  0,0,1 	op ^: result = result * base
232:     ST  0,-4(6) 	op ^: store result
233:     LD  0,-3(6) 	op ^: load exponent
234:    LDC  1,1(0) 	op ^: load const 1
235:    SUB  0,0,1 	op ^: exponent = exponent - 1
236:     ST  0,-3(6) 	op ^: store exponent
237:    LDA  7,-11(7) 	op ^: jmp back to loop
228:    JLE  0,9(7) 	op ^: exit loop if exponent <= 0
238:     LD  0,-5(6) 	op ^: load negative flag
240:    LDC  1,1(0) 	op ^: load 1
241:     LD  0,-4(6) 	op ^: load result
242:    DIV  0,1,0 	op ^: result = 1 / result
243:     ST  0,-4(6) 	op ^: store result
239:    JEQ  0,4(7) 	op ^: skip if exponent was >= 0
244:     LD  0,-4(6) 	op ^: load result
* <- Op
245:     LD  1,-1(6) 	op: load left
246:    MUL  0,1,0 	op *
* <- Op
247:     LD  1,0(6) 	op: load left
248:    SUB  0,1,0 	op -
* <- Op
249:     ST  0,0(6) 	op: push left
* -> Const
250:    LDC  0,680(0) 	load const
* <- Const
251:     LD  1,0(6) 	op: load left
252:    SUB  0,1,0 	op <
253:    JLT  0,2(7) 	br if true
254:    LDC  0,0(0) 	false case
255:    LDA  7,1(7) 	unconditional jmp
256:    LDC  0,1(0) 	true case
* <- Op
* if: jump to else belongs here
* -> write string "P y Q SI satisfacen la expresion (1 = si): "
258:    LDC  0,80(0) 	load char "P"
259:   OUTC  0,0,0 	write char
260:    LDC  0,32(0) 	load char " "
261:   OUTC  0,0,0 	write char
262:    LDC  0,121(0) 	load char "y"
263:   OUTC  0,0,0 	write char
264:    LDC  0,32(0) 	load char " "
265:   OUTC  0,0,0 	write char
266:    LDC  0,81(0) 	load char "Q"
267:   OUTC  0,0,0 	write char
268:    LDC  0,32(0) 	load char " "
269:   OUTC  0,0,0 	write char
270:    LDC  0,83(0) 	load char "S"
271:   OUTC  0,0,0 	write char
272:    LDC  0,73(0) 	load char "I"
273:   OUTC  0,0,0 	write char
274:    LDC  0,32(0) 	load char " "
275:   OUTC  0,0,0 	write char
276:    LDC  0,115(0) 	load char "s"
277:   OUTC  0,0,0 	write char
278:    LDC  0,97(0) 	load char "a"
279:   OUTC  0,0,0 	write char
280:    LDC  0,116(0) 	load char "t"
281:   OUTC  0,0,0 	write char
282:    LDC  0,105(0) 	load char "i"
283:   OUTC  0,0,0 	write char
284:    LDC  0,115(0) 	load char "s"
285:   OUTC  0,0,0 	write char
286:    LDC  0,102(0) 	load char "f"
287:   OUTC  0,0,0 	write char
288:    LDC  0,97(0) 	load char "a"
289:   OUTC  0,0,0 	write char
290:    LDC  0,99(0) 	load char "c"
291:   OUTC  0,0,0 	write char
292:    LDC  0,101(0) 	load char "e"
293:   OUTC  0,0,0 	write char
294:    LDC  0,110(0) 	load char "n"
295:   OUTC  0,0,0 	write char
296:    LDC  0,32(0) 	load char " "
297:   OUTC  0,0,0 	write char
298:    LDC  0,108(0) 	load char "l"
299:   OUTC  0,0,0 	write char
300:    LDC  0,97(0) 	load char "a"
301:   OUTC  0,0,0 	write char
302:    LDC  0,32(0) 	load char " "
303:   OUTC  0,0,0 	write char
304:    LDC  0,101(0) 	load char "e"
305:   OUTC  0,0,0 	write char
306:    LDC  0,120(0) 	load char "x"
307:   OUTC  0,0,0 	write char
308:    LDC  0,112(0) 	load char "p"
309:   OUTC  0,0,0 	write char
310:    LDC  0,114(0) 	load char "r"
311:   OUTC  0,0,0 	write char
312:    LDC  0,101(0) 	load char "e"
313:   OUTC  0,0,0 	write char
314:    LDC  0,115(0) 	load char "s"
315:   OUTC  0,0,0 	write char
316:    LDC  0,105(0) 	load char "i"
317:   OUTC  0,0,0 	write char
318:    LDC  0,111(0) 	load char "o"
319:   OUTC  0,0,0 	write char
320:    LDC  0,110(0) 	load char "n"
321:   OUTC  0,0,0 	write char
322:    LDC  0,32(0) 	load char " "
323:   OUTC  0,0,0 	write char
324:    LDC  0,40(0) 	load char "("
325:   OUTC  0,0,0 	write char
326:    LDC  0,49(0) 	load char "1"
327:   OUTC  0,0,0 	write char
328:    LDC  0,32(0) 	load char " "
329:   OUTC  0,0,0 	write char
330:    LDC  0,61(0) 	load char "="
331:   OUTC  0,0,0 	write char
332:    LDC  0,32(0) 	load char " "
333:   OUTC  0,0,0 	write char
334:    LDC  0,115(0) 	load char "s"
335:   OUTC  0,0,0 	write char
336:    LDC  0,105(0) 	load char "i"
337:   OUTC  0,0,0 	write char
338:    LDC  0,41(0) 	load char ")"
339:   OUTC  0,0,0 	write char
340:    LDC  0,58(0) 	load char ":"
341:   OUTC  0,0,0 	write char
342:    LDC  0,32(0) 	load char " "
343:   OUTC  0,0,0 	write char
* <- write string
* -> Const
344:    LDC  0,1(0) 	load const
* <- Const
345:    OUT  0,0,0 	write ac
* if: jump to end belongs here
257:    JEQ  0,89(7) 	if: jmp to else
* -> write string "P y Q NO satisfacen la expresion (0 = no): "
347:    LDC  0,80(0) 	load char "P"
348:   OUTC  0,0,0 	write char
349:    LDC  0,32(0) 	load char " "
350:   OUTC  0,0,0 	write char
351:    LDC  0,121(0) 	load char "y"
352:   OUTC  0,0,0 	write char
353:    LDC  0,32(0) 	load char " "
354:   OUTC  0,0,0 	write char
355:    LDC  0,81(0) 	load char "Q"
356:   OUTC  0,0,0 	write char
357:    LDC  0,32(0) 	load char " "
358:   OUTC  0,0,0 	write char
359:    LDC  0,78(0) 	load char "N"
360:   OUTC  0,0,0 	write char
361:    LDC  0,79(0) 	load char "O"
362:   OUTC  0,0,0 	write char
363:    LDC  0,32(0) 	load char " "
364:   OUTC  0,0,0 	write char
365:    LDC  0,115(0) 	load char "s"
366:   OUTC  0,0,0 	write char
367:    LDC  0,97(0) 	load char "a"
368:   OUTC  0,0,0 	write char
369:    LDC  0,116(0) 	load char "t"
370:   OUTC  0,0,0 	write char
371:    LDC  0,105(0) 	load char "i"
372:   OUTC  0,0,0 	write char
373:    LDC  0,115(0) 	load char "s"
374:   OUTC  0,0,0 	write char
375:    LDC  0,102(0) 	load char "f"
376:   OUTC  0,0,0 	write char
377:    LDC  0,97(0) 	load char "a"
378:   OUTC  0,0,0 	write char
379:    LDC  0,99(0) 	load char "c"
380:   OUTC  0,0,0 	write char
381:    LDC  0,101(0) 	load char "e"
382:   OUTC  0,0,0 	write char
383:    LDC  0,110(0) 	load char "n"
384:   OUTC  0,0,0 	write char
385:    LDC  0,32(0) 	load char " "
386:   OUTC  0,0,0 	write char
387:    LDC  0,108(0) 	load char "l"
388:   OUTC  0,0,0 	write char
389:    LDC  0,97(0) 	load char "a"
390:   OUTC  0,0,0 	write char
391:    LDC  0,32(0) 	load char " "
392:   OUTC  0,0,0 	write char
393:    LDC  0,101(0) 	load char "e"
394:   OUTC  0,0,0 	write char
395:    LDC  0,120(0) 	load char "x"
396:   OUTC  0,0,0 	write char
397:    LDC  0,112(0) 	load char "p"
398:   OUTC  0,0,0 	write char
399:    LDC  0,114(0) 	load char "r"
400:   OUTC  0,0,0 	write char
401:    LDC  0,101(0) 	load char "e"
402:   OUTC  0,0,0 	write char
403:    LDC  0,115(0) 	load char "s"
404:   OUTC  0,0,0 	write char
405:    LDC  0,105(0) 	load char "i"
406:   OUTC  0,0,0 	write char
407:    LDC  0,111(0) 	load char "o"
408:   OUTC  0,0,0 	write char
409:    LDC  0,110(0) 	load char "n"
410:   OUTC  0,0,0 	write char
411:    LDC  0,32(0) 	load char " "
412:   OUTC  0,0,0 	write char
413:    LDC  0,40(0) 	load char "("
414:   OUTC  0,0,0 	write char
415:    LDC  0,48(0) 	load char "0"
416:   OUTC  0,0,0 	write char
417:    LDC  0,32(0) 	load char " "
418:   OUTC  0,0,0 	write char
419:    LDC  0,61(0) 	load char "="
420:   OUTC  0,0,0 	write char
421:    LDC  0,32(0) 	load char " "
422:   OUTC  0,0,0 	write char
423:    LDC  0,110(0) 	load char "n"
424:   OUTC  0,0,0 	write char
425:    LDC  0,111(0) 	load char "o"
426:   OUTC  0,0,0 	write char
427:    LDC  0,41(0) 	load char ")"
428:   OUTC  0,0,0 	write char
429:    LDC  0,58(0) 	load char ":"
430:   OUTC  0,0,0 	write char
431:    LDC  0,32(0) 	load char " "
432:   OUTC  0,0,0 	write char
* <- write string
* -> Const
433:    LDC  0,0(0) 	load const
* <- Const
434:    OUT  0,0,0 	write ac
346:    LDA  7,88(7) 	jmp to end
* <- if
* End of execution.
435:   HALT  0,0,0 	
