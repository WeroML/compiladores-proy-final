* Compilacion a codigo TM
* File: Ejercicio 3 - Descuento por monto de compra.tm
* Standard prelude:
  0:     LD  6,0(0) 	load maxaddress from location 0
  1:     ST  0,0(0) 	clear location 0
* End of standard prelude.
* declaracion float: monto -> 0(5)
* declaracion float: descuento -> 1(5)
* declaracion float: pagar -> 2(5)
* -> write string "=== Ejercicio 3: Descuento por monto de compra ===\n"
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
 30:    LDC  0,51(0) 	load char "3"
 31:   OUTC  0,0,0 	write char
 32:    LDC  0,58(0) 	load char ":"
 33:   OUTC  0,0,0 	write char
 34:    LDC  0,32(0) 	load char " "
 35:   OUTC  0,0,0 	write char
 36:    LDC  0,68(0) 	load char "D"
 37:   OUTC  0,0,0 	write char
 38:    LDC  0,101(0) 	load char "e"
 39:   OUTC  0,0,0 	write char
 40:    LDC  0,115(0) 	load char "s"
 41:   OUTC  0,0,0 	write char
 42:    LDC  0,99(0) 	load char "c"
 43:   OUTC  0,0,0 	write char
 44:    LDC  0,117(0) 	load char "u"
 45:   OUTC  0,0,0 	write char
 46:    LDC  0,101(0) 	load char "e"
 47:   OUTC  0,0,0 	write char
 48:    LDC  0,110(0) 	load char "n"
 49:   OUTC  0,0,0 	write char
 50:    LDC  0,116(0) 	load char "t"
 51:   OUTC  0,0,0 	write char
 52:    LDC  0,111(0) 	load char "o"
 53:   OUTC  0,0,0 	write char
 54:    LDC  0,32(0) 	load char " "
 55:   OUTC  0,0,0 	write char
 56:    LDC  0,112(0) 	load char "p"
 57:   OUTC  0,0,0 	write char
 58:    LDC  0,111(0) 	load char "o"
 59:   OUTC  0,0,0 	write char
 60:    LDC  0,114(0) 	load char "r"
 61:   OUTC  0,0,0 	write char
 62:    LDC  0,32(0) 	load char " "
 63:   OUTC  0,0,0 	write char
 64:    LDC  0,109(0) 	load char "m"
 65:   OUTC  0,0,0 	write char
 66:    LDC  0,111(0) 	load char "o"
 67:   OUTC  0,0,0 	write char
 68:    LDC  0,110(0) 	load char "n"
 69:   OUTC  0,0,0 	write char
 70:    LDC  0,116(0) 	load char "t"
 71:   OUTC  0,0,0 	write char
 72:    LDC  0,111(0) 	load char "o"
 73:   OUTC  0,0,0 	write char
 74:    LDC  0,32(0) 	load char " "
 75:   OUTC  0,0,0 	write char
 76:    LDC  0,100(0) 	load char "d"
 77:   OUTC  0,0,0 	write char
 78:    LDC  0,101(0) 	load char "e"
 79:   OUTC  0,0,0 	write char
 80:    LDC  0,32(0) 	load char " "
 81:   OUTC  0,0,0 	write char
 82:    LDC  0,99(0) 	load char "c"
 83:   OUTC  0,0,0 	write char
 84:    LDC  0,111(0) 	load char "o"
 85:   OUTC  0,0,0 	write char
 86:    LDC  0,109(0) 	load char "m"
 87:   OUTC  0,0,0 	write char
 88:    LDC  0,112(0) 	load char "p"
 89:   OUTC  0,0,0 	write char
 90:    LDC  0,114(0) 	load char "r"
 91:   OUTC  0,0,0 	write char
 92:    LDC  0,97(0) 	load char "a"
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
* -> write string "Ingrese el monto de la compra: "
104:    LDC  0,73(0) 	load char "I"
105:   OUTC  0,0,0 	write char
106:    LDC  0,110(0) 	load char "n"
107:   OUTC  0,0,0 	write char
108:    LDC  0,103(0) 	load char "g"
109:   OUTC  0,0,0 	write char
110:    LDC  0,114(0) 	load char "r"
111:   OUTC  0,0,0 	write char
112:    LDC  0,101(0) 	load char "e"
113:   OUTC  0,0,0 	write char
114:    LDC  0,115(0) 	load char "s"
115:   OUTC  0,0,0 	write char
116:    LDC  0,101(0) 	load char "e"
117:   OUTC  0,0,0 	write char
118:    LDC  0,32(0) 	load char " "
119:   OUTC  0,0,0 	write char
120:    LDC  0,101(0) 	load char "e"
121:   OUTC  0,0,0 	write char
122:    LDC  0,108(0) 	load char "l"
123:   OUTC  0,0,0 	write char
124:    LDC  0,32(0) 	load char " "
125:   OUTC  0,0,0 	write char
126:    LDC  0,109(0) 	load char "m"
127:   OUTC  0,0,0 	write char
128:    LDC  0,111(0) 	load char "o"
129:   OUTC  0,0,0 	write char
130:    LDC  0,110(0) 	load char "n"
131:   OUTC  0,0,0 	write char
132:    LDC  0,116(0) 	load char "t"
133:   OUTC  0,0,0 	write char
134:    LDC  0,111(0) 	load char "o"
135:   OUTC  0,0,0 	write char
136:    LDC  0,32(0) 	load char " "
137:   OUTC  0,0,0 	write char
138:    LDC  0,100(0) 	load char "d"
139:   OUTC  0,0,0 	write char
140:    LDC  0,101(0) 	load char "e"
141:   OUTC  0,0,0 	write char
142:    LDC  0,32(0) 	load char " "
143:   OUTC  0,0,0 	write char
144:    LDC  0,108(0) 	load char "l"
145:   OUTC  0,0,0 	write char
146:    LDC  0,97(0) 	load char "a"
147:   OUTC  0,0,0 	write char
148:    LDC  0,32(0) 	load char " "
149:   OUTC  0,0,0 	write char
150:    LDC  0,99(0) 	load char "c"
151:   OUTC  0,0,0 	write char
152:    LDC  0,111(0) 	load char "o"
153:   OUTC  0,0,0 	write char
154:    LDC  0,109(0) 	load char "m"
155:   OUTC  0,0,0 	write char
156:    LDC  0,112(0) 	load char "p"
157:   OUTC  0,0,0 	write char
158:    LDC  0,114(0) 	load char "r"
159:   OUTC  0,0,0 	write char
160:    LDC  0,97(0) 	load char "a"
161:   OUTC  0,0,0 	write char
162:    LDC  0,58(0) 	load char ":"
163:   OUTC  0,0,0 	write char
164:    LDC  0,32(0) 	load char " "
165:   OUTC  0,0,0 	write char
* <- write string
166:     IN  0,0,0 	read real value
167:    LDC  1,0.0(0) 	read: load 0.0
168:    ADD  0,0,1 	read: ac = ac + 0.0
169:     ST  0,0(5) 	read: store value
* -> if
* -> Op
* -> Id
170:     LD  0,0(5) 	load id value
* <- Id
171:     ST  0,0(6) 	op: push left
* -> Const
172:    LDC  0,500.0(0) 	load const (int -> float)
* <- Const
173:     LD  1,0(6) 	op: load left
174:    SUB  0,1,0 	op <
175:    JLT  0,2(7) 	br if true
176:    LDC  0,0(0) 	false case
177:    LDA  7,1(7) 	unconditional jmp
178:    LDC  0,1(0) 	true case
* <- Op
* if: jump to else belongs here
* -> assign
* -> Const
180:    LDC  0,0.0(0) 	load const
* <- Const
181:     ST  0,1(5) 	assign: store value
* <- assign
* if: jump to end belongs here
179:    JEQ  0,3(7) 	if: jmp to else
* -> if
* -> Op
* -> Id
183:     LD  0,0(5) 	load id value
* <- Id
184:     ST  0,0(6) 	op: push left
* -> Const
185:    LDC  0,1000.0(0) 	load const (int -> float)
* <- Const
186:     LD  1,0(6) 	op: load left
187:    SUB  0,1,0 	op <=
188:    JLE  0,2(7) 	br if true
189:    LDC  0,0(0) 	false case
190:    LDA  7,1(7) 	unconditional jmp
191:    LDC  0,1(0) 	true case
* <- Op
* if: jump to else belongs here
* -> assign
* -> Op
* -> Id
193:     LD  0,0(5) 	load id value
* <- Id
194:     ST  0,0(6) 	op: push left
* -> Const
195:    LDC  0,0.05(0) 	load const
* <- Const
196:     LD  1,0(6) 	op: load left
197:    MUL  0,1,0 	op *
* <- Op
198:     ST  0,1(5) 	assign: store value
* <- assign
* if: jump to end belongs here
192:    JEQ  0,7(7) 	if: jmp to else
* -> if
* -> Op
* -> Id
200:     LD  0,0(5) 	load id value
* <- Id
201:     ST  0,0(6) 	op: push left
* -> Const
202:    LDC  0,7000.0(0) 	load const (int -> float)
* <- Const
203:     LD  1,0(6) 	op: load left
204:    SUB  0,1,0 	op <=
205:    JLE  0,2(7) 	br if true
206:    LDC  0,0(0) 	false case
207:    LDA  7,1(7) 	unconditional jmp
208:    LDC  0,1(0) 	true case
* <- Op
* if: jump to else belongs here
* -> assign
* -> Op
* -> Id
210:     LD  0,0(5) 	load id value
* <- Id
211:     ST  0,0(6) 	op: push left
* -> Const
212:    LDC  0,0.11(0) 	load const
* <- Const
213:     LD  1,0(6) 	op: load left
214:    MUL  0,1,0 	op *
* <- Op
215:     ST  0,1(5) 	assign: store value
* <- assign
* if: jump to end belongs here
209:    JEQ  0,7(7) 	if: jmp to else
* -> if
* -> Op
* -> Id
217:     LD  0,0(5) 	load id value
* <- Id
218:     ST  0,0(6) 	op: push left
* -> Const
219:    LDC  0,15000.0(0) 	load const (int -> float)
* <- Const
220:     LD  1,0(6) 	op: load left
221:    SUB  0,1,0 	op <=
222:    JLE  0,2(7) 	br if true
223:    LDC  0,0(0) 	false case
224:    LDA  7,1(7) 	unconditional jmp
225:    LDC  0,1(0) 	true case
* <- Op
* if: jump to else belongs here
* -> assign
* -> Op
* -> Id
227:     LD  0,0(5) 	load id value
* <- Id
228:     ST  0,0(6) 	op: push left
* -> Const
229:    LDC  0,0.18(0) 	load const
* <- Const
230:     LD  1,0(6) 	op: load left
231:    MUL  0,1,0 	op *
* <- Op
232:     ST  0,1(5) 	assign: store value
* <- assign
* if: jump to end belongs here
226:    JEQ  0,7(7) 	if: jmp to else
* -> assign
* -> Op
* -> Id
234:     LD  0,0(5) 	load id value
* <- Id
235:     ST  0,0(6) 	op: push left
* -> Const
236:    LDC  0,0.25(0) 	load const
* <- Const
237:     LD  1,0(6) 	op: load left
238:    MUL  0,1,0 	op *
* <- Op
239:     ST  0,1(5) 	assign: store value
* <- assign
233:    LDA  7,6(7) 	jmp to end
* <- if
216:    LDA  7,23(7) 	jmp to end
* <- if
199:    LDA  7,40(7) 	jmp to end
* <- if
182:    LDA  7,57(7) 	jmp to end
* <- if
* -> assign
* -> Op
* -> Id
240:     LD  0,0(5) 	load id value
* <- Id
241:     ST  0,0(6) 	op: push left
* -> Id
242:     LD  0,1(5) 	load id value
* <- Id
243:     LD  1,0(6) 	op: load left
244:    SUB  0,1,0 	op -
* <- Op
245:     ST  0,2(5) 	assign: store value
* <- assign
* -> write string "Descuento aplicado: $"
246:    LDC  0,68(0) 	load char "D"
247:   OUTC  0,0,0 	write char
248:    LDC  0,101(0) 	load char "e"
249:   OUTC  0,0,0 	write char
250:    LDC  0,115(0) 	load char "s"
251:   OUTC  0,0,0 	write char
252:    LDC  0,99(0) 	load char "c"
253:   OUTC  0,0,0 	write char
254:    LDC  0,117(0) 	load char "u"
255:   OUTC  0,0,0 	write char
256:    LDC  0,101(0) 	load char "e"
257:   OUTC  0,0,0 	write char
258:    LDC  0,110(0) 	load char "n"
259:   OUTC  0,0,0 	write char
260:    LDC  0,116(0) 	load char "t"
261:   OUTC  0,0,0 	write char
262:    LDC  0,111(0) 	load char "o"
263:   OUTC  0,0,0 	write char
264:    LDC  0,32(0) 	load char " "
265:   OUTC  0,0,0 	write char
266:    LDC  0,97(0) 	load char "a"
267:   OUTC  0,0,0 	write char
268:    LDC  0,112(0) 	load char "p"
269:   OUTC  0,0,0 	write char
270:    LDC  0,108(0) 	load char "l"
271:   OUTC  0,0,0 	write char
272:    LDC  0,105(0) 	load char "i"
273:   OUTC  0,0,0 	write char
274:    LDC  0,99(0) 	load char "c"
275:   OUTC  0,0,0 	write char
276:    LDC  0,97(0) 	load char "a"
277:   OUTC  0,0,0 	write char
278:    LDC  0,100(0) 	load char "d"
279:   OUTC  0,0,0 	write char
280:    LDC  0,111(0) 	load char "o"
281:   OUTC  0,0,0 	write char
282:    LDC  0,58(0) 	load char ":"
283:   OUTC  0,0,0 	write char
284:    LDC  0,32(0) 	load char " "
285:   OUTC  0,0,0 	write char
286:    LDC  0,36(0) 	load char "$"
287:   OUTC  0,0,0 	write char
* <- write string
* -> Id
288:     LD  0,1(5) 	load id value
* <- Id
289:    OUT  0,0,0 	write ac
* -> write string "Total a pagar: $"
290:    LDC  0,84(0) 	load char "T"
291:   OUTC  0,0,0 	write char
292:    LDC  0,111(0) 	load char "o"
293:   OUTC  0,0,0 	write char
294:    LDC  0,116(0) 	load char "t"
295:   OUTC  0,0,0 	write char
296:    LDC  0,97(0) 	load char "a"
297:   OUTC  0,0,0 	write char
298:    LDC  0,108(0) 	load char "l"
299:   OUTC  0,0,0 	write char
300:    LDC  0,32(0) 	load char " "
301:   OUTC  0,0,0 	write char
302:    LDC  0,97(0) 	load char "a"
303:   OUTC  0,0,0 	write char
304:    LDC  0,32(0) 	load char " "
305:   OUTC  0,0,0 	write char
306:    LDC  0,112(0) 	load char "p"
307:   OUTC  0,0,0 	write char
308:    LDC  0,97(0) 	load char "a"
309:   OUTC  0,0,0 	write char
310:    LDC  0,103(0) 	load char "g"
311:   OUTC  0,0,0 	write char
312:    LDC  0,97(0) 	load char "a"
313:   OUTC  0,0,0 	write char
314:    LDC  0,114(0) 	load char "r"
315:   OUTC  0,0,0 	write char
316:    LDC  0,58(0) 	load char ":"
317:   OUTC  0,0,0 	write char
318:    LDC  0,32(0) 	load char " "
319:   OUTC  0,0,0 	write char
320:    LDC  0,36(0) 	load char "$"
321:   OUTC  0,0,0 	write char
* <- write string
* -> Id
322:     LD  0,2(5) 	load id value
* <- Id
323:    OUT  0,0,0 	write ac
* End of execution.
324:   HALT  0,0,0 	
