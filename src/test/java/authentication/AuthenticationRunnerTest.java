package authentication;

import com.intuit.karate.junit5.Karate;

public class AuthenticationRunnerTest {
    @Karate.Test
    Karate auth(){
        return Karate.run("authentication").relativeTo(getClass());
    }
}
