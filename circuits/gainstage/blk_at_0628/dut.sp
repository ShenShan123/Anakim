* Adapted from Analog Circuits SKY130. analogtobi_0628, core. See docs/blocks.md.
.subckt blk_at_0628 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n8 n8 vss vss ${nmos} ${width}
${prefix}3 n9 n8 vss vss ${nmos} ${width}
${prefix}4 n10 vin1 n7 vss ${nmos} ${width}
${prefix}5 ib1 vin2 n7 vss ${nmos} ${width}
${prefix}6 n12 n6 vss vss ${nmos} ${width}
${prefix}7 n6 n6 n13 vss ${nmos} ${width}
${prefix}8 n7 n6 n12 vss ${nmos} ${width}
${prefix}9 n13 n6 vss vss ${nmos} ${width}
${prefix}10 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}11 n9 ib1 n10 vdd ${pmos} ${mir}
${prefix}12 n8 ib1 n11 vdd ${pmos} ${mir}
${prefix}13 n10 ib1 vdd vdd ${pmos} ${mir}
${prefix}14 n11 ib1 vdd vdd ${pmos} ${mir}
${prefix}15 n6 ib1 n14 vdd ${pmos} ${mir}
${prefix}16 ib1 ib1 n15 vdd ${pmos} ${mir}
${prefix}17 n14 ib1 vdd vdd ${pmos} ${mir}
${prefix}18 n15 ib1 vdd vdd ${pmos} ${mir}
C19 vout1 n9 1p
.ends blk_at_0628
