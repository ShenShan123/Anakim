* Analog Circuits SKY130, analogtobi_0589. See docs/source-audit.md.
.subckt port_at_0589 vdd vin1 vout1 vss
C1 n5 vss 1p
R2 n4 vout1 10k
R3 n5 vout1 10k
L4 vdd wireL4 5n
RL4 wireL4 vout1 1
${prefix}5 n4 n4 n5 vss ${nmos} ${width}
${prefix}6 vout1 n5 n6 vss ${nmos} ${mir}
${prefix}7 n6 vin1 vss vss ${nmos} ${mir}
.ends port_at_0589
