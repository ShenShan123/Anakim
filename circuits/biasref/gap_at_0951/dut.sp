* Analog Circuits SKY130, analogtobi_0951. See docs/source-audit.md.
.subckt gap_at_0951 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 vout1 vss vdd vdd ${pmos} ${mir}
${prefix}2 n9 vss vdd vdd ${pmos} ${mir}
${prefix}3 n8 vss vdd vdd ${pmos} ${mir}
${prefix}4 n7 vss vdd vdd ${pmos} ${mir}
${prefix}5 n16 vss vdd vdd ${pmos} ${mir}
${prefix}6 vss vb2 n10 vdd ${pmos} ${mir}
${prefix}7 vss vb2 n11 vdd ${pmos} ${mir}
${prefix}8 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n7 vss vss ${nmos} ${width}
${prefix}11 n10 n9 vss vss ${nmos} ${width}
${prefix}12 n14 vss vss vss ${nmos} ${width}
${prefix}13 vss vb1 n14 vss ${nmos} ${width}
${prefix}14 n15 vss vss vss ${nmos} ${width}
${prefix}15 vss vb1 n15 vss ${nmos} ${width}
R16 vout1 n12 10k
R17 n9 n13 10k
Q18 vss vss n12 external_pnp
Q19 vss vss n16 external_pnp
Q20 vss n16 n7 external_pnp
Q21 vss vss n8 external_pnp
Q22 vss n8 n13 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0951
