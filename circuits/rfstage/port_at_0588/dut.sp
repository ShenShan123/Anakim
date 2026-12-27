* Analog Circuits SKY130, analogtobi_0588. See docs/source-audit.md.
.subckt port_at_0588 vdd vin1 vout1 vss
C1 n4 vss 1p
R2 n4 vout1 10k
L3 vdd wireL3 5n
RL3 wireL3 vout1 1
${prefix}4 vout1 n4 n5 vss ${nmos} ${width}
${prefix}5 n5 vin1 vss vss ${nmos} ${mir}
.ends port_at_0588
