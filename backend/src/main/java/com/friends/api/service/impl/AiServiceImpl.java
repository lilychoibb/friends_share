package com.friends.api.service.impl;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import com.friends.api.model.dto.InsightDataDto;
import com.friends.api.model.enums.MoodType;
import com.friends.api.service.AiService;
import com.theokanning.openai.completion.chat.ChatCompletionRequest;
import com.theokanning.openai.completion.chat.ChatMessage;
import com.theokanning.openai.service.OpenAiService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Slf4j
@Service
public class AiServiceImpl implements AiService {

    private static final int TIMEOUT_SECONDS = 30;
    private static final double HIGH_CORRELATION_THRESHOLD = 0.7;
    private static final double NEGATIVE_CORRELATION_THRESHOLD = -0.3;
    private static final double HIGH_HAPPINESS_THRESHOLD = 70.0;
    private static final double LOW_HAPPINESS_THRESHOLD = 30.0;
    private static final double POSITIVE_ACTIVITY_THRESHOLD = 0.5;

    private final String apiKey;
    private final String model;
    private final int maxTokens;
    private final double temperature;

    public AiServiceImpl(
            @Value("${openai.api.key:}") String apiKey,
            @Value("${openai.model:gpt-3.5-turbo}") String model,
            @Value("${openai.max-tokens:150}") int maxTokens,
            @Value("${openai.temperature:0.7}") double temperature) {
        this.apiKey = apiKey;
        this.model = model;
        this.maxTokens = maxTokens;
        this.temperature = temperature;
    }

    @Override
    public String generatePersonalizedInsights(InsightDataDto insightData) {
        // API 키가 없거나 비어있는 경우 바로 fallback 사용
        if (apiKey == null || apiKey.trim().isEmpty()) {
            log.warn("OpenAI API 키가 설정되지 않았습니다. Fallback 분석을 사용합니다.");
            return generateFallbackInsights(insightData);
        }

        try {
            OpenAiService service = createOpenAiService();
            List<ChatMessage> messages = createChatMessages(insightData);

            return sendOpenAiRequest(service, messages);
        } catch (Exception e) {
            log.error("OpenAI 개인화 분석 생성 중 오류 발생: {}", e.getMessage(), e);
            return generateFallbackInsights(insightData);
        }
    }

    private OpenAiService createOpenAiService() {
        return new OpenAiService(apiKey, Duration.ofSeconds(TIMEOUT_SECONDS));
    }

    private List<ChatMessage> createChatMessages(InsightDataDto data) {
        List<ChatMessage> messages = new ArrayList<>();
        messages.add(createSystemMessage());
        messages.add(createUserMessage(data));
        return messages;
    }

    private ChatMessage createSystemMessage() {
        return new ChatMessage("system", """
                당신은 따뜻하고 통찰력 있는 개인 데이터 분석가입니다.
                사용자의 감정, 활동, 날씨 등 다양한 데이터를 종합적으로 분석하여 개인화된 인사이트를 제공합니다.
                단순히 날씨와 감정의 상관관계만이 아닌, 사용자가 자신에 대해 더 잘 이해할 수 있도록 도와주세요.
                어떤 활동을 했을 때 기분이 좋은지, 어떤 패턴이 감정에 영향을 미치는지 등의 분석을 제공하세요.
                분석은 명확하고 친근하게 작성하고, 사용자를 직접 '당신'이라고 부르며, 긍정적인 메시지를 포함하세요.
                
                중요: 절대로 마크다운 형식(**, __, #, * 등)을 사용하지 마세요. 일반 텍스트로만 작성해주세요.
                강조가 필요한 경우에도 마크다운 기호를 사용하지 말고 일반 텍스트로만 표현하세요.
                
                감정 타입은 반드시 한글로 표현해주세요:
                - 'very_happy' → '매우 행복'
                - 'happy' → '행복'
                - 'neutral' → '보통'
                - 'sad' → '슬픔'
                - 'very_sad' → '매우 슬픔'
                - 'anxious' → '불안'
                - 'stressed' → '스트레스'
                - 'tired' → '피곤'
                - 'excited' → '신남'
                - 'relaxed' → '편안'
                
                다시 한 번 강조합니다: 어떤 경우에도 **, *, _, __, # 같은 마크다운 기호를 사용하지 마세요.
                """);
    }

    private ChatMessage createUserMessage(InsightDataDto data) {
        String activityInsights = buildActivityCorrelationInsights(data.getActivityCorrelations());
        String moodActivityInsights = buildMoodActivityInsights(data.getCommonActivitiesByMood());
        String weatherInfo = buildWeatherInfo(data.getMostCommonWeather(), data.getAverageTemperature());
        String prompt = createPrompt(data, weatherInfo, activityInsights, moodActivityInsights);

        return new ChatMessage("user", prompt);
    }

    private String buildActivityCorrelationInsights(Map<String, Double> activityCorrelations) {
        if (activityCorrelations == null || activityCorrelations.isEmpty()) {
            return "";
        }

        StringBuilder insights = new StringBuilder("활동과 감정의 상관관계 분석 결과:\n");
        for (Map.Entry<String, Double> entry : activityCorrelations.entrySet()) {
            addCorrelationInsight(insights, entry.getKey(), entry.getValue());
        }

        return insights.toString();
    }

    private void addCorrelationInsight(StringBuilder insights, String activity, Double correlation) {
        if (correlation > HIGH_CORRELATION_THRESHOLD) {
            insights.append(String.format("- '%s' 활동은 긍정적인 감정과 강한 연관성이 있습니다(%.2f).\n",
                    activity, correlation));
        } else if (correlation < NEGATIVE_CORRELATION_THRESHOLD) {
            insights.append(String.format("- '%s' 활동은 부정적인 감정과 연관성이 있을 수 있습니다(%.2f).\n",
                    activity, correlation));
        }
    }

    private String buildMoodActivityInsights(Map<MoodType, List<String>> commonActivitiesByMood) {
        if (commonActivitiesByMood == null || commonActivitiesByMood.isEmpty()) {
            return "";
        }

        StringBuilder insights = new StringBuilder("감정별 자주 하는 활동:\n");
        for (Map.Entry<MoodType, List<String>> entry : commonActivitiesByMood.entrySet()) {
            addMoodActivityInsight(insights, entry.getKey(), entry.getValue());
        }

        return insights.toString();
    }

    private void addMoodActivityInsight(StringBuilder insights, MoodType mood, List<String> activities) {
        if (activities == null || activities.isEmpty()) {
            return;
        }

        insights.append(String.format("- '%s' 감정일 때 주로: %s\n",
                getMoodTypeInKorean(mood),
                String.join(", ", activities)));
    }

    private String buildWeatherInfo(String mostCommonWeather, Double averageTemperature) {
        if (mostCommonWeather != null && averageTemperature != null) {
            return String.format("가장 많이 기록된 날씨는 '%s'이며, 평균 기온은 %.1f°C입니다. ",
                    mostCommonWeather, averageTemperature);
        } else if (mostCommonWeather != null) {
            return String.format("가장 많이 기록된 날씨는 '%s'입니다. ", mostCommonWeather);
        } else if (averageTemperature != null) {
            return String.format("평균 기온은 %.1f°C입니다. ", averageTemperature);
        }

        return "";
    }

    private String createPrompt(InsightDataDto data, String weatherInfo,
                                String activityInsights, String moodActivityInsights) {
        return String.format("""
                        지난 %d일 동안 당신은 꾸준히 감정을 기록해왔어요. 
                        최근 감정 패턴을 분석한 결과, 당신의 행복 비율은 %.1f%%이며, 가장 자주 기록된 감정은 '%s'입니다.
                        %s
                                            
                        %s
                                            
                        %s
                                            
                        위 데이터를 바탕으로, 사용자가 자신에 대해 더 잘 이해할 수 있도록 개인화된 인사이트를 제공해주세요.
                        단순히 날씨와 감정의 상관관계만이 아닌, 어떤 활동을 했을 때 기분이 좋은지, 어떤 패턴이 있는지 등
                        사용자가 자신의 행동과 감정 패턴을 더 잘 이해할 수 있도록 도와주세요.
                        감정 개선을 위한 실용적인 제안을 포함하면 좋습니다.
                        
                        중요: 마크다운 형식(**, *, _, # 등)을 절대 사용하지 말고 일반 텍스트로만 응답해주세요.
                        """,
                data.getStreakDays(),
                data.getHappinessPercentage(),
                getMoodTypeInKorean(data.getMostFrequentMood()),
                weatherInfo,
                activityInsights,
                moodActivityInsights);
    }

    private String sendOpenAiRequest(OpenAiService service, List<ChatMessage> messages) {
        ChatCompletionRequest completionRequest = ChatCompletionRequest.builder()
                .messages(messages)
                .model(model)
                .maxTokens(maxTokens)
                .temperature(temperature)
                .build();

        String response = service.createChatCompletion(completionRequest)
                .getChoices().get(0).getMessage().getContent();
                
        // OpenAI 응답에서 마크다운 형식 제거
        return removeMarkdownFormatting(response);
    }

    // 마크다운 형식을 제거하는 헬퍼 메서드
    private String removeMarkdownFormatting(String text) {
        if (text == null) {
            return "";
        }
        
        // 기본적인 마크다운 형식 제거
        String processed = text.replaceAll("\\*\\*", "")  // ** 제거
                             .replaceAll("\\*", "")      // * 제거
                             .replaceAll("__", "")       // __ 제거
                             .replaceAll("_", "")        // _ 제거
                             .replaceAll("##", "")       // ## 제거
                             .replaceAll("#", "")        // # 제거
                             .replaceAll("`", "");       // ` 제거
        
        return processed;
    }

    private String generateFallbackInsights(InsightDataDto data) {
        StringBuilder text = new StringBuilder();

        addStreakDaysInsight(text, data.getStreakDays());
        addHappinessPercentageInsight(text, data.getHappinessPercentage());
        text.append(String.format("가장 자주 느낀 감정은 %s입니다.\n\n",
                getMoodTypeInKorean(data.getMostFrequentMood())));

        addActivityCorrelationInsights(text, data.getActivityCorrelations());

        text.append("\n\n자신에 대해 더 잘 이해하기 위해 계속해서 감정과 활동을 기록해보세요.");

        return text.toString();
    }

    private void addStreakDaysInsight(StringBuilder text, int streakDays) {
        if (streakDays > 0) {
            text.append(String.format("연속 %d일 동안 감정을 기록했습니다! ", streakDays));
        }

        text.append("더 많이 기록할수록 분석이 더 정확해집니다. ");
    }

    private void addHappinessPercentageInsight(StringBuilder text, double happinessPercentage) {
        if (happinessPercentage > HIGH_HAPPINESS_THRESHOLD) {
            text.append("최근에 꽤 긍정적인 감정을 느끼고 있네요! ");
        } else if (happinessPercentage < LOW_HAPPINESS_THRESHOLD) {
            text.append("최근에 다소 부정적인 감정을 경험하고 있네요. ");
        }
    }

    private void addActivityCorrelationInsights(StringBuilder text, Map<String, Double> activityCorrelations) {
        if (activityCorrelations == null || activityCorrelations.isEmpty()) {
            return;
        }

        text.append("활동과 감정의 연관성을 분석했습니다: ");

        boolean foundPositive = findPositiveActivity(text, activityCorrelations);

        if (!foundPositive) {
            text.append("\n더 많은 데이터가 쌓이면 어떤 활동이 당신의 기분을 좋게 하는지 더 정확히 알 수 있을 거예요.");
        }
    }

    private boolean findPositiveActivity(StringBuilder text, Map<String, Double> activityCorrelations) {
        for (Map.Entry<String, Double> entry : activityCorrelations.entrySet()) {
            if (entry.getValue() > POSITIVE_ACTIVITY_THRESHOLD) {
                text.append(String.format("\n'%s' 활동을 할 때 기분이 더 좋아지는 경향이 있습니다. ",
                        entry.getKey()));
                return true;
            }
        }

        return false;
    }

    // 무드 타입을 한글로 변환하는 헬퍼 메서드
    private String getMoodTypeInKorean(MoodType moodType) {
        if (moodType == null) {
            return "알 수 없음";
        }
        
        switch (moodType) {
            case VERY_HAPPY:
                return "매우 행복";
            case HAPPY:
                return "행복";
            case NEUTRAL:
                return "보통";
            case SAD:
                return "슬픔";
            case VERY_SAD:
                return "매우 슬픔";
            case ANXIOUS:
                return "불안";
            case STRESSED:
                return "스트레스";
            case TIRED:
                return "피곤";
            case EXCITED:
                return "신남";
            case RELAXED:
                return "편안";
            default:
                return moodType.toClientString();
        }
    }
}
