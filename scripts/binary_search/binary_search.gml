// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function binary_search(listI, valueI, delegateI = undefined) {
	var l = 0;
	var r = array_length(listI);
	delegateI ??= function(list2I, indexI) { return list2I[indexI] };
	while (l != r-1) {
		var m = floor((l+r)/2);
		if (delegateI(listI, m) > valueI) {
			r = m;
		}else {
			l = m;
		}
	}
	// show_debug_message(delegateI(listI, l));
	return (delegateI(listI, l) == valueI) ? l : undefined;
}