* Adapted from Analog Circuits SKY130. analogtobi_0663, core. See docs/blocks.md.
.subckt blk_at_0663 ib1 ib2 vdd vin1 vout1 vss
C1 ib2 n8 1p
${prefix}2 vdd ib2 vout1 vss ${nmos} ${width}
${prefix}3 ib2 n8 vss vss ${nmos} ${width}
${prefix}4 n8 n7 vss vss ${nmos} ${width}
${prefix}5 n7 n7 vss vss ${nmos} ${width}
${prefix}6 n7 n6 ib1 vdd ${pmos} ${mir}
${prefix}7 n8 vss ib1 vdd ${pmos} ${mir}
R8 n6 vout1 10k
R9 n6 vin1 10k
.ends blk_at_0663
