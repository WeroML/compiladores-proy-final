* Compilacion a codigo TM
* File: Ejercicio 1 - Expresion (A+B)^2 entre 3.tm
* Standard prelude:
  0:     LD  6,0(0) 	load maxaddress from location 0
  1:     ST  0,0(0) 	clear location 0
* End of standard prelude.
* declaracion int: a -> 0(5)
* declaracion int: b -> 1(5)
* declaracion float: resultado -> 2(5)
* -> write string "=== Ejercicio 1: (A + B)^2 / 3 ===\n"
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
 30:    LDC  0,49(0) 	load char "1"
 31:   OUTC  0,0,0 	write char
 32:    LDC  0,58(0) 	load char ":"
 33:   OUTC  0,0,0 	write char
 34:    LDC  0,32(0) 	load char " "
 35:   OUTC  0,0,0 	write char
 36:    LDC  0,40(0) 	load char "("
 37:   OUTC  0,0,0 	write char
 38:    LDC  0,65(0) 	load char "A"
 39:   OUTC  0,0,0 	write char
 40:    LDC  0,32(0) 	load char " "
 41:   OUTC  0,0,0 	write char
 42:    LDC  0,43(0) 	load char "+"
 43:   OUTC  0,0,0 	write char
 44:    LDC  0,32(0) 	load char " "
 45:   OUTC  0,0,0 	write char
 46:    LDC  0,66(0) 	load char "B"
 47:   OUTC  0,0,0 	write char
 48:    LDC  0,41(0) 	load char ")"
 49:   OUTC  0,0,0 	write char
 50:    LDC  0,94(0) 	load char "^"
 51:   OUTC  0,0,0 	write char
 52:    LDC  0,50(0) 	load char "2"
 53:   OUTC  0,0,0 	write char
 54:    LDC  0,32(0) 	load char " "
 55:   OUTC  0,0,0 	write char
 56:    LDC  0,47(0) 	load char "/"
 57:   OUTC  0,0,0 	write char
 58:    LDC  0,32(0) 	load char " "
 59:   OUTC  0,0,0 	write char
 60:    LDC  0,51(0) 	load char "3"
 61:   OUTC  0,0,0 	write char
 62:    LDC  0,32(0) 	load char " "
 63:   OUTC  0,0,0 	write char
 64:    LDC  0,61(0) 	load char "="
 65:   OUTC  0,0,0 	write char
 66:    LDC  0,61(0) 	load char "="
 67:   OUTC  0,0,0 	write char
 68:    LDC  0,61(0) 	load char "="
 69:   OUTC  0,0,0 	write char
 70:    LDC  0,10(0) 	load char "\n"
 71:   OUTC  0,0,0 	write char
* <- write string
* -> write string "Ingrese A: "
 72:    LDC  0,73(0) 	load char "I"
 73:   OUTC  0,0,0 	write char
 74:    LDC  0,110(0) 	load char "n"
 75:   OUTC  0,0,0 	write char
 76:    LDC  0,103(0) 	load char "g"
 77:   OUTC  0,0,0 	write char
 78:    LDC  0,114(0) 	load char "r"
 79:   OUTC  0,0,0 	write char
 80:    LDC  0,101(0) 	load char "e"
 81:   OUTC  0,0,0 	write char
 82:    LDC  0,115(0) 	load char "s"
 83:   OUTC  0,0,0 	write char
 84:    LDC  0,101(0) 	load char "e"
 85:   OUTC  0,0,0 	write char
 86:    LDC  0,32(0) 	load char " "
 87:   OUTC  0,0,0 	write char
 88:    LDC  0,65(0) 	load char "A"
 89:   OUTC  0,0,0 	write char
 90:    LDC  0,58(0) 	load char ":"
 91:   OUTC  0,0,0 	write char
 92:    LDC  0,32(0) 	load char " "
 93:   OUTC  0,0,0 	write char
* <- write string
 94:     IN  0,0,0 	read integer value
 95:     ST  0,0(5) 	read: store value
* -> write string "Ingrese B: "
 96:    LDC  0,73(0) 	load char "I"
 97:   OUTC  0,0,0 	write char
 98:    LDC  0,110(0) 	load char "n"
 99:   OUTC  0,0,0 	write char
100:    LDC  0,103(0) 	load char "g"
101:   OUTC  0,0,0 	write char
102:    LDC  0,114(0) 	load char "r"
103:   OUTC  0,0,0 	write char
104:    LDC  0,101(0) 	load char "e"
105:   OUTC  0,0,0 	write char
106:    LDC  0,115(0) 	load char "s"
107:   OUTC  0,0,0 	write char
108:    LDC  0,101(0) 	load char "e"
109:   OUTC  0,0,0 	write char
110:    LDC  0,32(0) 	load char " "
111:   OUTC  0,0,0 	write char
112:    LDC  0,66(0) 	load char "B"
113:   OUTC  0,0,0 	write char
114:    LDC  0,58(0) 	load char ":"
115:   OUTC  0,0,0 	write char
116:    LDC  0,32(0) 	load char " "
117:   OUTC  0,0,0 	write char
* <- write string
118:     IN  0,0,0 	read integer value
119:     ST  0,1(5) 	read: store value
* -> assign
* -> Op
* -> Op
* -> Op
* -> Id
120:     LD  0,0(5) 	load id value
* <- Id
121:     ST  0,0(6) 	op: push left
* -> Id
122:     LD  0,1(5) 	load id value
* <- Id
123:     LD  1,0(6) 	op: load left
124:    ADD  0,1,0 	op +
* <- Op
125:     ST  0,0(6) 	op ^: save base
* -> Const
126:    LDC  0,2(0) 	load const
* <- Const
127:     ST  0,-1(6) 	op ^: save exponent
128:    LDC  0,1.0(0) 	op ^: result = 1
129:     ST  0,-2(6) 	op ^: save result
130:    LDC  0,0(0) 	op ^: negative = 0
131:     ST  0,-3(6) 	op ^: save negative flag
132:     LD  0,-1(6) 	op ^: load exponent
134:    LDC  1,0(0) 	op ^: load 0
135:    SUB  0,1,0 	op ^: exponent = -exponent
136:     ST  0,-1(6) 	op ^: store exponent
137:    LDC  0,1(0) 	op ^: negative = 1
138:     ST  0,-3(6) 	op ^: store negative flag
133:    JGE  0,5(7) 	op ^: skip if exponent >= 0
* op ^: loop comes back here
139:     LD  0,-1(6) 	op ^: load exponent
141:     LD  0,-2(6) 	op ^: load result
142:     LD  1,0(6) 	op ^: load base
143:    MUL  0,0,1 	op ^: result = result * base
144:     ST  0,-2(6) 	op ^: store result
145:     LD  0,-1(6) 	op ^: load exponent
146:    LDC  1,1(0) 	op ^: load const 1
147:    SUB  0,0,1 	op ^: exponent = exponent - 1
148:     ST  0,-1(6) 	op ^: store exponent
149:    LDA  7,-11(7) 	op ^: jmp back to loop
140:    JLE  0,9(7) 	op ^: exit loop if exponent <= 0
150:     LD  0,-3(6) 	op ^: load negative flag
152:    LDC  1,1.0(0) 	op ^: load 1
153:     LD  0,-2(6) 	op ^: load result
154:    DIV  0,1,0 	op ^: result = 1 / result
155:     ST  0,-2(6) 	op ^: store result
151:    JEQ  0,4(7) 	op ^: skip if exponent was >= 0
156:     LD  0,-2(6) 	op ^: load result
157:    LDC  1,0.0(0) 	int -> float: load 0.0
158:    ADD  0,0,1 	int -> float: ac = ac + 0.0
* <- Op
159:     ST  0,0(6) 	op: push left
* -> Const
160:    LDC  0,3.0(0) 	load const
* <- Const
161:     LD  1,0(6) 	op: load left
162:    DIV  0,1,0 	op /
* <- Op
163:     ST  0,2(5) 	assign: store value
* <- assign
* -> write string "(A + B)^2 / 3 = "
164:    LDC  0,40(0) 	load char "("
165:   OUTC  0,0,0 	write char
166:    LDC  0,65(0) 	load char "A"
167:   OUTC  0,0,0 	write char
168:    LDC  0,32(0) 	load char " "
169:   OUTC  0,0,0 	write char
170:    LDC  0,43(0) 	load char "+"
171:   OUTC  0,0,0 	write char
172:    LDC  0,32(0) 	load char " "
173:   OUTC  0,0,0 	write char
174:    LDC  0,66(0) 	load char "B"
175:   OUTC  0,0,0 	write char
176:    LDC  0,41(0) 	load char ")"
177:   OUTC  0,0,0 	write char
178:    LDC  0,94(0) 	load char "^"
179:   OUTC  0,0,0 	write char
180:    LDC  0,50(0) 	load char "2"
181:   OUTC  0,0,0 	write char
182:    LDC  0,32(0) 	load char " "
183:   OUTC  0,0,0 	write char
184:    LDC  0,47(0) 	load char "/"
185:   OUTC  0,0,0 	write char
186:    LDC  0,32(0) 	load char " "
187:   OUTC  0,0,0 	write char
188:    LDC  0,51(0) 	load char "3"
189:   OUTC  0,0,0 	write char
190:    LDC  0,32(0) 	load char " "
191:   OUTC  0,0,0 	write char
192:    LDC  0,61(0) 	load char "="
193:   OUTC  0,0,0 	write char
194:    LDC  0,32(0) 	load char " "
195:   OUTC  0,0,0 	write char
* <- write string
* -> Id
196:     LD  0,2(5) 	load id value
* <- Id
197:    OUT  0,0,0 	write ac
* End of execution.
198:   HALT  0,0,0 	
