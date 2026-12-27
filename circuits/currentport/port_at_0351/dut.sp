* Analog Circuits SKY130, analogtobi_0351. See docs/source-audit.md.
.subckt port_at_0351 vdd vin1 vout1 vss
${prefix}1 n4 vin1 vss vss ${nmos} ${width}
${prefix}2 vdd n4 vout1 vss ${nmos} ${mir}
R3 vdd n4 10k
R4 vout1 vin1 10k
R5 vout1 vss 10k
C6 n4 vss 1p
C7 vin1 vss 1p
C8 vout1 vss 1p
.ends port_at_0351
