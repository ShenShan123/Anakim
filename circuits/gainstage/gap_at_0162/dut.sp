* Analog Circuits SKY130, analogtobi_0162. See docs/source-audit.md.
.subckt gap_at_0162 vdd vin1 vout1 vss
C1 vout1 vss 1p
${prefix}2 vdd vout1 vout1 vss ${nmos} ${width}
${prefix}3 vout1 vin1 vss vss ${nmos} ${mir}
R4 vdd vout1 10k
.ends gap_at_0162
