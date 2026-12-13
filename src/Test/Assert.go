package assert

func AssertImpl(message string, success bool) {
	if !success {
		panic(message)
	}
}

func CheckThrows[U, A any](fn func(U) A) bool {
	var success bool
	func() {
		defer func() {
			if r := recover(); r != nil {
				success = true
			}
		}()
		var u U
		fn(u)
		success = false
	}()
	return success
}
