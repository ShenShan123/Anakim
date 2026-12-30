* Resistive feedback broadens the response of a complementary RF driver.
.subckt rf_shunt vin1 vout1 vdd vss
Cin vin1 gate 10p
Rfb vout1 gate 20k
${prefix}1 vout1 gate vss vss ${nmos} ${width} M=4
${prefix}2 vout1 gate vdd vdd ${pmos} ${mir} M=8
.ends rf_shunt
