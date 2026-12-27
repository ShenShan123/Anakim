* Analog Circuits SKY130, analogtobi_0664. See docs/source-audit.md.
.subckt port_at_0664 vdd vout1 vss
${prefix}1 n10 n15 n13 vss ${nmos} ${width}
${prefix}2 n16 n15 n5 vss ${nmos} ${width}
${prefix}3 vout1 n16 n9 n8 ${pmos} ${mir}
${prefix}4 n9 n17 vdd n8 ${pmos} ${mir}
${prefix}5 n11 n17 vdd n6 ${pmos} ${mir}
${prefix}6 n12 n17 vdd n7 ${pmos} ${mir}
${prefix}7 n17 n16 n12 n7 ${pmos} ${mir}
${prefix}8 n10 n16 n11 n6 ${pmos} ${mir}
Q9 vss vss n14 external_pnp
Q10 vss vss n13 external_pnp
R11 n5 n14 10k
R12 vout1 vss 10k
R13 n17 n16 10k
D14 vss n16 external_d
.model external_d D is=1e-14 n=1 rs=1
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends port_at_0664
