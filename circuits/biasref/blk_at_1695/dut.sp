* Adapted from Analog Circuits SKY130. analogtobi_1695, core. See docs/blocks.md.
.subckt blk_at_1695 vb1 vdd vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n9 n10 n8 vss ${nmos} ${width}
${prefix}4 n7 n11 n8 vss ${nmos} ${width}
${prefix}5 n8 n5 vss vss ${nmos} ${width}
${prefix}6 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n5 n5 vss vss ${nmos} ${width}
${prefix}11 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}12 n6 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n6 vdd vdd ${pmos} ${mir}
Q16 n12 n12 n10 external_pnp
Q17 n13 n13 n14 external_pnp
Q18 vss vss n13 external_pnp
Q19 vss vss n12 external_pnp
R20 vout1 n10 10k
R21 vout1 n11 10k
R22 n11 n14 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1695
