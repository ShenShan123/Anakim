* Adapted from Analog Circuits SKY130. analogtobi_1607, core. See docs/blocks.md.
.subckt blk_at_1607 vdd vout1 vss
${prefix}1 n12 n12 vss vss ${nmos} ${width}
${prefix}2 vout1 n12 vss vss ${nmos} ${width}
${prefix}3 n9 n10 n8 vss ${nmos} ${width}
${prefix}4 n6 n11 n8 vss ${nmos} ${width}
${prefix}5 n8 n4 vss vss ${nmos} ${width}
${prefix}6 n12 n6 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}10 n4 n4 vss vss ${nmos} ${width}
${prefix}11 n4 n5 vdd vdd ${pmos} ${mir}
R12 n5 vss 10k
${prefix}13 n5 n5 vdd vdd ${pmos} ${mir}
Q14 vss vss n7 external_pnp
Q15 vss vss n10 external_pnp
R16 vout1 n10 10k
R17 vout1 n11 10k
R18 n11 n7 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1607
