* Adapted from Analog Circuits SKY130. analogtobi_0886, core. See docs/blocks.md.
.subckt blk_at_0886 ib1 ib2 vdd vin1 vin2 vout1 vss
${prefix}1 n9 ib2 n13 vdd ${pmos} ${mir}
${prefix}2 n8 ib2 n14 vdd ${pmos} ${mir}
${prefix}3 n13 vin2 n11 vdd ${pmos} ${mir}
${prefix}4 ib2 ib2 n11 vdd ${pmos} ${mir}
${prefix}5 n14 vin1 n11 vdd ${pmos} ${mir}
${prefix}6 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}7 n11 ib1 vdd vdd ${pmos} ${mir}
${prefix}8 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n7 vss vss ${nmos} ${width}
${prefix}11 vdd n9 n10 vss ${nmos} ${width}
${prefix}12 n12 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n9 n8 n12 vss ${nmos} ${width}
${prefix}15 n8 n8 n7 vss ${nmos} ${width}
C16 vout1 n9 1p
.ends blk_at_0886
