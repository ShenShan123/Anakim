* Analog Circuits SKY130, analogtobi_0239. See docs/source-audit.md.
* Supply the open drain while keeping the external 10 kohm load to ground.
.subckt gap_pullup vdd vin1 vout1 vss
${prefix}1 vout1 n4 vss vss ${nmos} ${width}
${prefix}2 n4 vin1 vss vss ${nmos} ${mir}
R3 n4 vdd 10k
Rpull vdd vout1 10k
.ends gap_pullup
